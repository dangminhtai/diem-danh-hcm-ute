---
name: gs-changelog
description: "Old name of /write-changelog. Prints one line, then runs /write-changelog."
---

Work in Điểm Danh. Read .game-studio/CODEX.md for paths, evidence, and Codex tool equivalents. Follow the user's scope and project conventions. Historical examples and defaults do not authorize changes outside the task.

Arguments: [version|sprint-number]

# $gs-changelog — old name of $gs-write-changelog

Several AI tools keep `$gs-changelog` for a command of their own, so this skill is now
`$gs-write-changelog`.

1. Print this line exactly, as the first line of your reply:

   $gs-changelog is now $gs-write-changelog. Running $gs-write-changelog.

2. Run the `write-changelog` skill with the Skill tool, passing these arguments unchanged
   (none, if this is empty): the arguments supplied with this skill

Do nothing else here: `$gs-write-changelog` does the work.
