# Infinite Source

## THIS IS AN EXPERIMENTAL ORCHESTRATOR. IT IS GUARANTEED TO MUNCH TOKENS. MAY CAUSE CONFUSION, ANGER, SADNESS, AND SPIKES IN BLOOD PRESSURE.

(But it may also produce something really cool.)

A Claude Code plugin that sets up an agent team in any git repository with one command, `/infinite-source:setup`.

## Why Infinite Source

Most multi-agent tools are orchestrators: they let agents split up work, message each other and share a task list, and they leave you to work out how a request gets from an idea to shipped code. Infinite Source supplies that path, a working process with an owner for every step.

Every request goes through the same steps. You write a sentence in a GitHub issue. A spec writer turns it into a spec whose acceptance anyone can check with a yes or no, and a red team agent that wrote none of it tries to show it is wrong. You approve it by adding one label. Agents build it, the red team tests the evidence, and you get a done comment of at most 150 words. A list in infinite-source/TEAM.md says which decisions are yours and which the lead makes without asking you.

Hooks and tools hold the agents to the process, so it rests on code rather than on agents remembering instructions. Work reaches main only through a landing tool that merges, runs the tests and pushes if they pass. A spawn gate refuses a task that is not ready, and guards block a direct push to main and code edits outside a worktree. When agents make the same mistake twice, the fix is a new hook or test rather than another line of rules.

Each agent does one task and exits. What it learned goes on the task in Beads, so a crash or a context reset loses nothing, and no idle agent pays to rebuild its context while it waits. The rules stay small: a test caps them at 150 lines, and a weekly gardener report shows which ones cost more than they return.

## Requires Beads

**The team requires [Beads](https://github.com/steveyegge/beads), the `bd` task tracker.** Every task is a bead, and the agents, the spawn gate and the planner all read it. Without `bd` the setup stops before changing anything and tells you how to install it (`brew install beads`, or `npm install -g @beads/bd`).

It also needs:
- the GitHub CLI, `gh`, authenticated for the repo (or run with `--no-github` and create the labels later);
- the [beads-planner](../beads-planner) plugin, 0.2.0 or later, which the lead uses to turn an approved spec into beads;
- `python3` (the tools and tests use the standard library only) and `jq` (for the agent-brief hook).

## What you get
- **One lead** (`INFINITE_SOURCE_ROLE=lead claude`) that hands out work, decides, and talks to you. **One-shot agents** that each do one bead and exit.
- **Eight roles**, each answering one question, built into `.claude/agents/`: strategist, gardener, spec writer, experience designer, red team, blind checker, product reviewer, fresh-eyes reader.
- **The build flow**: you open a GitHub issue with a sentence; a spec writer drafts a spec and a 200-word brief; the experience designer and red team go over it; you approve with the label `approved_spec`; the lead breaks it into beads; agents build; the red team attacks the evidence; you get a done comment of at most 150 words. Labels: `drafting`, `pending_approval`, `approved_spec`, `proposal`, `in_progress`, `bug`.
- **A weekly idea round** (three scouts, the strategist, the red team, at most two proposals) and **a weekly gardener report** on what the rules cost.
- **Mechanisms, not rules**: agents land work only through `infinite-source/tools/land.py` (lock, merge main, fast tests, push only if they pass; a hook refuses a direct push to main); a spawn gate that refuses a bead that is not ready or a role spawned as the wrong agent type; guards on shell writes in worktrees, code edits in the shared checkout, closing past a blocker and email addresses in commands; a protected-folders guard (`protected_folders` in infinite-source/project.json, empty by default) that lets only the agent of a bead carrying the folder's label read or list a folder of items that must stay unseen; a check that every generated file matches a fresh build; and `infinite-source/tools/scratch.py`, which lists closed beads' scratch folders for a person to delete.
- **A small rule budget**: the team's rule files carry at most 150 rule lines, and a test holds it there.

## Two layers
The **general layer** is the same in every repo, and each run of the setup brings it up to date (`infinite-source/VERSION` says which version). The **project layer** is yours: your vision, product test, the checks every feature passes, your never-do list, the product reviewer's checklist and your glossary. The setup writes it once from eight questions, marks what you did not say as DRAFT, and never overwrites it.

## Renamed from hive
This plugin was called hive until 0.4.0. Run `/infinite-source:setup` in a repo that has a `hive/` folder and the setup moves it over: it renames the folder to `infinite-source/` with `git mv`, rewrites the paths in your project files, replaces the hooks and the CLAUDE.md block, and moves `~/.hive/<slug>` to `~/.infinite-source/<slug>`. Then start the lead with `INFINITE_SOURCE_ROLE=lead claude` instead of `HIVE_ROLE=lead claude`, and uninstall the old plugin with `/plugin uninstall hive@john-claude-skills`.

## Install
```
/plugin marketplace add jbdamask/john-claude-skills
/plugin install infinite-source@john-claude-skills
```

## Use
```
/infinite-source:setup
```
The skill asks eight questions in one message (name, who the product is for, the fast test command, money caps, the lead's name, whether to create the GitHub labels, where the lead posts updates, and where it puts questions and tasks only you can do), then runs `skills/setup/scripts/setup.py`. That script checks the prerequisites, writes both layers, runs `bd init` if needed, builds the agent definitions and the agent brief, runs `infinite-source/tests`, creates the labels and commits. Run it again at any time to update: it asks nothing, keeps your files and says what changed.

We recommend a Slack DM for the lead's brief technical updates and a human task board for the questions and tasks only you can do, so neither waits on you checking the lead's terminal. The board can live in any tool the lead's session has a connector for, such as Notion, Linear or Jira; the setup asks for its link. The lead's session also needs the Slack connector.

Then start the lead with `INFINITE_SOURCE_ROLE=lead claude` and open a GitHub issue with one sentence on what you want to see.

## Structure
```
infinite-source/
├── .claude-plugin/plugin.json
└── skills/setup/
    ├── SKILL.md
    ├── scripts/setup.py
    └── template/
        ├── general/            # copied into the repo on every run
        ├── project/            # written once, never overwritten
        └── settings-hooks.json # merged into .claude/settings.json
```
