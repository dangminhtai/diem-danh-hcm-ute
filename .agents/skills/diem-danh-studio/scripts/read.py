"""Read pinned Game Studios documentation without executing template commands."""
import argparse
import hashlib
from pathlib import Path
import sys
import zipfile

BUNDLE = Path(__file__).resolve().parents[1] / "references" / "game-studios.zip"
DIGEST = "1290f39070c6c0acb015795c3f4a39e3145051e0ee9fe41b1f664e1d501e776e"
PATHS = {
    "skill": ".claude/skills/{}/SKILL.md",
    "agent": ".claude/agents/{}.md",
    "rule": ".claude/rules/{}.md",
    "genre": ".claude/genres/chipsets/{}.md",
}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("items", nargs="*", help="workflow, agent:name, rule:name, genre:name or archive path")
    parser.add_argument("--list", action="store_true", help="list available references")
    parser.add_argument("--check", action="store_true", help="verify archive and counts")
    args = parser.parse_args()
    if hashlib.sha256(BUNDLE.read_bytes()).hexdigest() != DIGEST:
        parser.error("Unexpected Game Studios snapshot. Check the pinned source before use.")
    with zipfile.ZipFile(BUNDLE) as bundle:
        names = set(bundle.namelist())
        lookup = {}
        for kind, pattern in PATHS.items():
            start, end = pattern.split("{}")
            for path in names:
                if path.startswith(start) and path.endswith(end):
                    name = path[len(start):-len(end)]
                    if "/" not in name:
                        lookup[name if kind == "skill" else kind + ":" + name] = path
        if args.check:
            skills = sum(":" not in k for k in lookup)
            agents = sum(k.startswith("agent:") for k in lookup)
            if bundle.testzip() or (skills, agents) != (78, 49):
                parser.error("Incomplete Game Studios snapshot")
            print(f"OK - {skills} workflows, {agents} roles, {len(names)} files")
        if args.list or not (args.items or args.check):
            print("\n".join(sorted(lookup)))
        for item in args.items:
            path = lookup.get(item, item)
            if path not in names:
                parser.error(f"Unknown reference {item!r}. Use --list.")
            print(bundle.read(path).decode("utf-8"))


if __name__ == "__main__":
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    main()
