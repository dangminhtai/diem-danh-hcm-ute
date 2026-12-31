---
name: gs-settings
description: "Old name of /project-settings. Prints one line, then runs /project-settings."
---

Work in Điểm Danh. Read .game-studio/CODEX.md for paths, evidence, and Codex tool equivalents. Follow the user's scope and project conventions. Historical examples and defaults do not authorize changes outside the task.

Arguments: [key | key=value | --local key=value]

# $gs-settings — old name of $gs-project-settings

Several AI tools keep `$gs-settings` for a command of their own, so this skill is now
`$gs-project-settings`.

1. Print this line exactly, as the first line of your reply:

   $gs-settings is now $gs-project-settings. Running $gs-project-settings.

2. Run the `project-settings` skill with the Skill tool, passing these arguments unchanged
   (none, if this is empty): the arguments supplied with this skill

Do nothing else here: `$gs-project-settings` does the work.
