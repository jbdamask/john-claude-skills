#!/usr/bin/env python3
"""Give the lead its runbook, infinite-source/LEAD.md, at the right moments. Never blocks.

  lead_context.py start    SessionStart: the whole of infinite-source/LEAD.md, only when the session runs with INFINITE_SOURCE_ROLE=lead,
                           so a plain `claude` never boots as a second lead.
  lead_context.py checkin  UserPromptSubmit: the "Check-in" section, only when the prompt starts "INFINITE SOURCE CHECK-IN"
                          (or "HIVE CHECK-IN", from a job made before the rename).

Claude Code cuts a hook's added text at about 10,000 characters. Over BUDGET, the hook sends a short instruction
to read the file instead, so the lead never gets a silently cut-short runbook.
"""
import json
import os
import sys
from pathlib import Path

BUDGET = 8500
LEAD = Path(__file__).resolve().parents[1] / "LEAD.md"


def section(text: str, title: str) -> str:
    out, keep = [], False
    for line in text.splitlines(keepends=True):
        if line.startswith("## "):
            keep = line[3:].startswith(title)
        if keep:
            out.append(line)
    return "".join(out)


def main() -> int:
    mode = sys.argv[1] if len(sys.argv) > 1 else ""
    if mode == "start":
        if os.environ.get("INFINITE_SOURCE_ROLE") != "lead":
            return 0
        event, intro = "SessionStart", "You are the lead. This is the current infinite-source/LEAD.md; follow it."
        title = None
    elif mode == "checkin":
        try:
            prompt = json.load(sys.stdin).get("prompt", "")
        except Exception:
            return 0
        if not prompt.lstrip().startswith(("INFINITE SOURCE CHECK-IN", "HIVE CHECK-IN")):
            return 0
        event, intro = "UserPromptSubmit", "Check-in: do every step of this section of the current infinite-source/LEAD.md, in order."
        title = "Check-in"
    else:
        return 0
    try:
        text = LEAD.read_text(encoding="utf-8")
        body = text if title is None else section(text, title)
    except OSError:
        body = ""
    ctx = intro + "\n\n" + body
    if not body or len(ctx) > BUDGET:
        ctx = intro + f"\n\nThe text is too large to add or missing. Before anything else, read {LEAD}."
    print(json.dumps({"hookSpecificOutput": {"hookEventName": event, "additionalContext": ctx}}))
    return 0


if __name__ == "__main__":
    sys.exit(main())
