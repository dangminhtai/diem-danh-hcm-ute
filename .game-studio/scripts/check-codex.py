"""Check the project port against the pinned offline catalog. Python 3.11+."""
import json
from pathlib import Path
import re
import tomllib
import zipfile

ROOT = Path(__file__).resolve().parents[2]
SKILLS = ROOT / ".agents/skills"
ROLES = ROOT / ".codex/agents"
STUDIO = ROOT / ".game-studio"


def require(condition, message):
    if not condition:
        raise SystemExit(message)


def main():
    with zipfile.ZipFile(SKILLS / "diem-danh-studio/references/game-studios.zip") as bundle:
        names = set(bundle.namelist())
    workflows = {p.split("/")[2] for p in names if re.fullmatch(r"\.claude/skills/[^/]+/SKILL\.md", p)}
    roles = {Path(p).stem for p in names if re.fullmatch(r"\.claude/agents/[^/]+\.md", p)}
    require((len(workflows), len(roles)) == (78, 49), "Unexpected snapshot")
    manifest = json.loads((STUDIO / "manifest.json").read_text(encoding="utf8"))
    for key, expected in (("skills", workflows), ("agents", roles)):
        require(set(manifest[key]) == expected, f"Catalog mismatch: {key}")
    for path in manifest["hashes"]:
        require((ROOT / path).is_file(), f"Missing file: {path}")
    texts = []
    manual = 0
    for name in workflows:
        label = "gs-" + name
        folder = SKILLS / label
        header, body = (folder / "SKILL.md").read_text(encoding="utf8").split("\n---\n", 1)
        fields = header.splitlines()
        require(fields[:2] == ["---", "name: " + label], f"Invalid name: {label}")
        require(json.loads(fields[2].removeprefix("description: ")) and body.strip(), label)
        policy = folder / "agents/openai.yaml"
        if policy.exists():
            require("allow_implicit_invocation: false" in policy.read_text(), label)
            manual += 1
        texts.extend(f.read_text(encoding="utf8") for f in folder.rglob("*.md"))
    require(manual == 8, "Check invocation policy")
    for name in roles:
        role = tomllib.loads((ROLES / (name + ".toml")).read_text(encoding="utf8"))
        require(role["name"] == name and role["description"] and role["developer_instructions"].strip(), name)
        texts.append(role["developer_instructions"])
    for text in texts:
        for ref in re.findall(r"\$gs-([a-z0-9-]+)", text):
            require(ref in workflows, f"Unknown workflow: {ref}")
        require(not re.search(r"^!\x60|\$\{CLAUDE_SKILL_DIR\}", text, re.M), "Claude expansion left in port")
    print(f"OK - {len(workflows)} skills ({manual} explicit only), {len(roles)} agent definitions")


if __name__ == "__main__":
    main()
