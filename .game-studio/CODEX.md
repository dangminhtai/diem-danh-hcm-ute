# Điểm Danh · Codex Game Studio

Work from the repository root. Answer in Vietnamese. This game uses Godot 4.8 Forward+, GDScript and Windows x64. The site in web/ is a separate campus viewer.
Read Photorealistic/Game/Story/cot-truyen.txt for canon, the chapter files for dialogue and Photorealistic/Game/Scripts for actual behavior.
The story stays open at gate F. Protect checkpoints. For geography use NGUON.md and the positions in Grounds.json and NightCampus.json.
The source generator for Nhân is Photorealistic/Tools/relay_cast.py. Regenerate Relay.glb after editing that model.

## Running workflows

Invoke a skill as $gs-name. Follow its SKILL.md and adjacent references. See .game-studio/INDEX.md.
Use named Codex roles in .codex/agents when delegation is requested. Provide relevant facts, scope and evidence. If a role is unavailable, read its instructions locally and disclose this fallback.
Use native search, editing, planning and user questions. Claude-only UI, tool names, hook events, automatic memory, teams and turn limits are workflow guidance. Current Codex permissions and user instructions govern all actions. Do not run hooks automatically.
Read project.yaml. Use Git Bash for shell helpers on Windows, for example:
~~~powershell
& 'C:/Program Files/Git/bin/bash.exe' .game-studio/hooks/yaml-helper.sh resolve_config --keys engine_values,engine_row,specialists,automation
~~~
Use existing documents for scoped reviews. Report unavailable evidence. Do not invent sprint data. Keep QA work under Rebuilt/ unless tracked reports are requested.
Run python -X utf8 Photorealistic/Tools/run.py check for startup. For a full route use test --headless --fixed-fps 60 --quit-after 80000 -- --qa=tai. Check the final PASS in Photorealistic/QA/test.log. Other modes include tai-layout, tai-carbon, tai-map-frames and tai-carbon-frames. For frames omit --headless and supply --out=<existing absolute folder> after --. For a build choose an unused DIEMDANH_OUT path and call the runner with build.
The pinned .game-studio/engine-reference/godot docs describe 4.7. Verify differences against Godot 4.8 before relying on them.
Check this port with Python 3.11+ using `python -X utf8 .game-studio/scripts/check-codex.py`. This checks structure and references, not model execution.
Source: [Claude Code Game Studios v1.3.0](https://github.com/donchitos/claude-code-game-studios/tree/abc0de79d6ceb0b5d7aa693945849b3937afbe6a). See LICENSE. The original workflows and roles remain available through diem-danh-studio. Use the original checkout for Claude-specific framework self-tests.
