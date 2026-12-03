# The team

Everything the agent team needs lives here, apart from the product's code. Installed by the `/infinite-source:setup` skill (version in infinite-source/VERSION). A second run of the setup updates the team's files and never touches the project's.

**Requires Beads** (the `bd` task tracker, https://github.com/steveyegge/beads): every task is a bead, and the agents, the spawn gate and the planner all read it. Also the `gh` command and the beads-planner plugin, 0.2.0 or later.

Start the lead with `INFINITE_SOURCE_ROLE=lead claude` in the repo root. Then open a GitHub issue with one sentence on what you want to see.

## The team's files (updated by the setup)
| File | What it holds |
|---|---|
| infinite-source/BRIEF.md | The agent brief every one-shot agent gets at start (built into .beads/PRIME.md) |
| infinite-source/TEAM.md | How we work, landing, generated files, who decides, beads |
| infinite-source/LEAD.md | The lead's runbook |
| infinite-source/BUILD.md | The flow from a GitHub issue to a finished feature |
| infinite-source/FIXES.md | Bug fixes and the blind check |
| infinite-source/WRITING.md | Rules for text people read |
| infinite-source/CRONS.md | The lead's scheduled jobs |
| infinite-source/ROLES.json | The roles, built into .claude/agents/ by infinite-source/tools/roles.py |
| infinite-source/STRATEGIST.md, infinite-source/GARDENER.md, infinite-source/RED-TEAM.md, infinite-source/EXPERIENCE.md, infinite-source/FRESH-EYES.md, infinite-source/PRODUCT-REVIEW.md | Role briefs |
| .beads/PLANNING.md | Conventions for the beads-planner plugin |
| infinite-source/tools/ | roles, brief, generated, land, scratch, spec_brief, issue_check, team_use, term, crons |
| infinite-source/hooks/ | The guards (wired in .claude/settings.json) |
| infinite-source/tests/ | Tests for all of it: `python3 -m unittest discover -s infinite-source/tests` |

## The project's files (yours; the setup never overwrites them)
| File | What it holds |
|---|---|
| infinite-source/VISION.md | Who the product is for and what it is for |
| infinite-source/PROJECT.md | Checks every feature passes, the never-do list, spend caps, where reports go |
| infinite-source/project.json | Settings the tools read: name, fast tests, main branch, paths agents may edit in the shared checkout |
| infinite-source/PRINCIPLES.md | How to choose when no rule does |
| infinite-source/strategy/PRODUCT-TEST.md | The one test that says whether the product is worth using |
| infinite-source/REVIEW-CHECKLIST.md | The product reviewer's checklist |
| infinite-source/DEFINITIONS.jsonl | The glossary |
| infinite-source/GENERATED.json | The project's own generated files and the commands that check them |
