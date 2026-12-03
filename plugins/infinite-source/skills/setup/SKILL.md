---
name: setup
description: Sets up an agent team in the current git repository (requires Beads, the bd task tracker, plus the gh command and the beads-planner plugin 0.2.0 or later). Installs one long-lived lead and one-shot agents that each do one bead, eight role agents (strategist, gardener, spec writer, experience designer, red team, blind checker, product reviewer, fresh-eyes reader), the build flow from a GitHub issue to a finished feature, the guard hooks, the landing tool and their tests, all under infinite-source/. Use when the user says "/infinite-source:setup", "set up Infinite Source", "install the agent team", "set up the team in this repo", or wants to update a repo's Infinite Source to the latest version, or to move a repo from hive (this plugin's old name) to Infinite Source.
---

# Set up Infinite Source

**This team requires Beads, the `bd` task tracker** (https://github.com/steveyegge/beads): every task is a bead, and the agents, the spawn gate and the planner all read it. It also needs the `gh` command and the beads-planner plugin, 0.2.0 or later. Tell the user this first, before anything else. If `bd` is not installed, the script stops, says why and how to install it, and changes nothing.

The script does all the copying; you only ask the questions and run it.

## What it installs
- The general layer, the same in every repo and updated by each run: rule files and role briefs in infinite-source/, tools in infinite-source/tools/ (roles, brief, generated, land, scratch, spec_brief, issue_check, team_use, term, crons), guard hooks in infinite-source/hooks/, their tests in infinite-source/tests/, .beads/PRIME.md and .beads/PLANNING.md, the hooks in .claude/settings.json, the role agents in .claude/agents/, a short block in CLAUDE.md. infinite-source/VERSION says which version.
- The project layer, written once from the answers and never overwritten: infinite-source/project.json, VISION.md, PROJECT.md, PRINCIPLES.md, strategy/PRODUCT-TEST.md, REVIEW-CHECKLIST.md, DEFINITIONS.jsonl, GENERATED.json. Parts the user did not say are marked DRAFT.

## Steps
1. If `infinite-source/project.json` or `hive/project.json` already exists, this is an update: ask nothing and go to step 3. A repo with `hive/` was installed under this plugin's old name, and the script moves it over (step 4 shows what it moved). If its infinite-source/PROJECT.md "Reports" section still sends everything to the terminal, tell the user once, after step 4, that you recommend a Slack DM for updates and a human task board (Notion, Linear, Jira or any board the lead has a connector for) for their questions and tasks, set in that section.
2. Ask the user these in ONE message, numbered, and wait for the answers:
   1. The project's name.
   2. Who the product's user is and what it is for, in a sentence or two.
   3. The fast test command (the one that must pass before any push, e.g. `pytest -q -m "not slow"`).
   4. Money caps (e.g. "no pay-per-use API spend; $10 a day on X"). Default: no pay-per-use spend without their yes.
   5. The lead's name, used as its bd actor. Default: `lead`.
   6. Create the GitHub labels now? Default: yes.
   7. Where should the lead post brief technical updates? Recommended: a Slack DM to the user, so updates reach them away from the terminal (the lead's session needs the Slack connector). Default: the lead's terminal.
   8. Where should the lead put questions and tasks only the user can do? Recommended: a human task board in any tool the lead's session has a connector for, such as Notion, Linear or Jira; ask which tool and for the board's link. The tool doesn't matter to the lead, as long as the connector is set up. Default: the lead's terminal.
   Say before the list that you recommend setting up both 7 and 8. Write the answers to a JSON file in your scratch folder with keys `name`, `user`, `fast_tests`, `spend`, `lead`, `labels` (true or false), `updates` (e.g. "a Slack DM to @jane"), `human_tasks` (e.g. "the Linear board at <link>"; name the tool and the link); leave `updates` or `human_tasks` out to keep the default.
3. Run, from the repo root: `python3 <this skill's directory>/scripts/setup.py --answers <that file>` (on an update, no `--answers`). Add `--no-github` if the user said no to labels or has no GitHub remote yet.
4. Show the user what the script printed: what it added, updated or kept, the test result, the commit, and the two next steps it ends with (start the lead with `INFINITE_SOURCE_ROLE=lead claude`; open a GitHub issue with one sentence). If it stopped, show its message as is.

The script commits only its own paths, with a plain message and no attribution lines. It never pushes.
