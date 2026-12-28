"""Package the verified EXE and trailer into Dist using only the Python standard library."""
import argparse
import hashlib
import json
import re
import shutil
import zipfile
from pathlib import Path
from tempfile import TemporaryDirectory

BASE = Path(__file__).resolve().parents[1]
GAME = BASE / "Game"
DIST = BASE / "Dist"


def digest(path):
    with path.open("rb") as file:
        return hashlib.file_digest(file, "sha256").hexdigest()


def require(condition, message):
    if not condition:
        raise ValueError(message)


def add_to_zip(archive, name, path):
    # Use stable entry metadata. Keep the build free of paths from the author's machine.
    entry = zipfile.ZipInfo(name, (1980, 1, 1, 0, 0, 0))
    entry.create_system = 0
    entry.external_attr = 0x20
    entry.compress_type = zipfile.ZIP_DEFLATED
    with path.open("rb") as source, archive.open(entry, "w") as target:
        shutil.copyfileobj(source, target, length=1024 * 1024)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--headless", action="store_true",
                        help="Package a standalone CI build after automated QA, without a trailer")
    args = parser.parse_args()
    version = re.search(r'config/version="(\d+\.\d+\.\d+)"',
                        (GAME / "project.godot").read_text(encoding="utf8")).group(1)
    name = f"DiemDanh-v{version}"
    exe = BASE / "Build" / "DiemDanh.exe"
    clip = BASE / "Preview" / "Gameplay.mp4"
    report = "QA/ci/verification.json" if args.headless else "QA/release/verification.json"
    tests = json.loads((BASE / report).read_bytes())
    require(tests["standalone_copy"] and tests["sha256"] == digest(exe),
            "The EXE must match the standalone test report")
    cases = ["storage", "navigation", "systems", "route", "resume", "controls", "cinema", "grounds"]
    if not args.headless:
        cases.extend(["review", "graphics", "soundcheck", "perf"])
        media = json.loads((BASE / "QA/footage/clip.json").read_bytes())
        require(media["failures"] == 0 and digest(clip) == media["sha256_clip"]
                and tests["sha256"] == media["sha256_exe"],
                "The video must match the verified gameplay capture")
    for case in cases:
        result = tests["cases"][case]
        require(result["result"] == "PASS" and result["checks"] > 0 and result["failures"] == 0
                and not result["errors"] and result["return"] == 0, f"Test failed: {case}")

    guide = BASE / "Release/CHOI-NGAY.txt"
    require("v" + version in guide.read_text(encoding="utf8"), "Update the quick start version")
    files = {"DiemDanh.exe": exe, guide.name: guide}
    for folder in ("Credits", "Typography"):
        for file in sorted((GAME / folder).glob("*.txt")):
            files[file.relative_to(GAME).as_posix()] = file
    require("Credits/Godot-LICENSE.txt" in files and
            "Credits/Godot-COPYRIGHT.txt" in files and
            sum(name.endswith("-OFL.txt") for name in files) == 3, "Incomplete credits")
    DIST.mkdir(exist_ok=True)
    with TemporaryDirectory(dir=DIST) as temp:
        work = Path(temp) / "outputs"
        work.mkdir()
        # The portable package links back to the reference renders in this tag.
        sources = Path(temp) / "NGUON.md"
        url = f"https://github.com/dangminhtai/diem-danh-hcm-ute/blob/v{version}/Views/"
        references = (BASE.parent / "NGUON.md").read_text(encoding="utf8")
        sources.write_text(references.replace("](Views/", "](" + url), encoding="utf8", newline="\n")
        files[sources.name] = sources
        archive = work / f"{name}-Windows-x64.zip"
        folder = f"DiemDanh-{version}/"
        with zipfile.ZipFile(archive, "w") as target:
            for path, file in files.items():
                add_to_zip(target, folder + path, file)
        with zipfile.ZipFile(archive) as source:
            require(set(source.namelist()) == {folder + path for path in files}, "Bad file list")
            for path, file in files.items():
                with source.open(folder + path) as data:
                    require(hashlib.file_digest(data, "sha256").hexdigest() == digest(file),
                            f"Archive check failed: {path}")
        shutil.copyfile(exe, work / exe.name)
        if not args.headless:
            shutil.copyfile(clip, work / f"{name}-Gameplay.mp4")
        outputs = sorted(work.iterdir())
        checksums = work / "SHA256SUMS.txt"
        checksums.write_text("".join(f"{digest(f)}  {f.name}\n" for f in outputs),
                             encoding="ascii", newline="\n")
        for file in outputs + [checksums]:
            checksum = digest(file)
            print(file.name, file.stat().st_size, checksum)
            target = DIST / file.name
            if not target.is_file() or digest(target) != checksum:
                file.replace(target)


if __name__ == "__main__":
    main()
