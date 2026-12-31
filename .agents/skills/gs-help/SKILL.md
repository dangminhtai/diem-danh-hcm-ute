---
name: gs-help
description: "Old name of /next-step. Prints one line, then runs /next-step."
---

Work in Điểm Danh. Read .game-studio/CODEX.md for paths, evidence, and Codex tool equivalents. Follow the user's scope and project conventions. Historical examples and defaults do not authorize changes outside the task.

Arguments: [optional: what you just finished, e.g. 'finished design-review' or 'stuck on ADRs']

# $gs-help — old name of $gs-next-step

Most AI tools keep `$gs-help` for a command of their own, so this skill is now
`$gs-next-step`.

1. Print this line exactly, as the first line of your reply:

   $gs-help is now $gs-next-step. Running $gs-next-step.

2. Run the `next-step` skill with the Skill tool, passing these arguments unchanged
   (none, if this is empty): the arguments supplied with this skill

Do nothing else here: `$gs-next-step` does the work.
