"""Exercise the actual packaged game without the repository or imported assets.

python Season2/kiem_tra.py path/to/DiemDanh-NguoiKyThay.exe --out qa-win
On Linux only, --runtime is a Godot 4.8 *release* template. In that mode the
EXE provides the embedded pack, not the executable code under test.
"""
import argparse
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import time


def run():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("exe", type=Path)
    parser.add_argument("--out", type=Path, required=True, help="New results folder")
    parser.add_argument("--runtime", type=Path, help="Linux release runtime for data-only tests")
    parser.add_argument("--compat", action="store_true", help="Use OpenGL for graphics checks")
    parser.add_argument("--headless-only", action="store_true")
    args = parser.parse_args()
    if os.name != "nt" and not args.runtime:
        parser.error("Native EXE tests require Windows. For a Linux data test, provide --runtime.")
    results = args.out.resolve()
    results.mkdir(exist_ok=False, parents=True)
    digest = hashlib.sha256(args.exe.read_bytes()).hexdigest()
    platform = "windows-native" if not args.runtime else "linux-embedded-data"
    print(platform, digest, flush=True)
    rows = []
    cases = ["s2", "s2touch", "s2walk", "s2audit"]
    if not args.headless_only:
        cases.append("s2review")
    with tempfile.TemporaryDirectory(prefix="DD-S2-") as tmp:
        work = Path(tmp)
        env = os.environ.copy()
        # Use dedicated OS storage in addition to the game's qa-* profile names.
        env["XDG_DATA_HOME"] = str(work / "userdata")
        if args.runtime:
            binary = work / "Episode.x86_64"
            shutil.copy2(args.runtime, binary)
            binary.chmod(0o700)
            shutil.copyfile(args.exe, work / "Episode.pck")
        else:
            binary = work / "Episode.exe"
            shutil.copyfile(args.exe, binary)
        for case in cases:
            out = results / case
            out.mkdir()
            render = case not in ("s2", "s2touch") and not args.headless_only
            cmd = [str(binary), "--log-file", str(out / "godot.log"), "--audio-driver", "Dummy"]
            if render:
                cmd += ["--windowed", "--resolution", "1152x648", "--fixed-fps", "15"]
                if args.compat:
                    cmd += ["--rendering-method", "gl_compatibility"]
            else:
                cmd += ["--headless", "--fixed-fps", "60"]
            cmd += ["--quit-after", "30000", "--", "--qa=" + case, "--out=" + str(out)]
            start = time.monotonic()
            try:
                with (out / "stdout.log").open("wb") as log:
                    task = subprocess.run(cmd, cwd=work, env=env, stdout=log,
                                          stderr=subprocess.STDOUT, timeout=420)
                data = json.loads((out / (case + ".json")).read_text(encoding="utf-8"))
                if task.returncode or data["failures"] or data["render"] != render:
                    raise ValueError("Exit, assertion or renderer failure")
                if data["test"] != case:
                    raise ValueError("Wrong suite")
                if case != "s2review" and (not data["checks"] or not all(x[0] for x in data["checks"])):
                    raise ValueError("Missing or failing assertions")
                if render and case == "s2review" and len(list(out.glob("*_night.png"))) != 6:
                    raise ValueError("Missing room pairs")
                if render and case != "s2review" and not (out / "16_end.png").is_file():
                    raise ValueError("Missing final screen")
                status = "CAPTURED" if case == "s2review" else "PASS"
            except (OSError, ValueError, KeyError, subprocess.TimeoutExpired) as exc:
                status = "FAIL " + str(exc)
            rows.append(dict(case=case, status=status, elapsed=round(time.monotonic()-start, 2)))
            print(rows[-1], flush=True)
            (results / "report.json").write_text(json.dumps(
                dict(sha256=digest, platform=platform, results=rows), ensure_ascii=False,
                indent=2), encoding="utf-8")
    return int(any(r["status"].startswith("FAIL") for r in rows))


if __name__ == "__main__":
    raise SystemExit(run())
