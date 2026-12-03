#!/usr/bin/env python3
"""Keep the lead's live scheduled jobs (their ids and expiry dates) outside the repo, and say which need action.

  python3 infinite-source/tools/crons.py                          list each row of infinite-source/CRONS.md: its job, expiry, and
                                                       "missing" or "renew" when the lead must act
  python3 infinite-source/tools/crons.py record <row> <job id>    after creating or renewing the job for that row

Why: infinite-source/CRONS.md is the schedule (id, cron, prompt) and the setup rewrites it on every run, so anything the
lead wrote into it was lost. A job id belongs to the session that made it, so the record lives with the other
runtime files in ~/.infinite-source/<slug>/crons.json, which the setup never touches. Recurring jobs expire 30 days after
creation (7 days for jobs made on Claude Code before 2.1.330); --days overrides. A job is due for renewal when
it expires within --renew-days (default 2).
"""
from __future__ import annotations

import argparse
import datetime as dt
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import project  # noqa: E402

EXPIRY_DAYS = 30


def state_file() -> Path:
    return project.runtime_home() / "crons.json"


def rows(crons_md: Path) -> list[str]:
    """The id in the first cell of each row of the table in infinite-source/CRONS.md."""
    ids = []
    for line in crons_md.read_text(encoding="utf-8").splitlines():
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        if not line.lstrip().startswith("|") or not cells[0] or cells[0] == "id" or set(cells[0]) <= set("-: "):
            continue
        ids.append(cells[0].strip("`"))
    return ids


def load(path: Path) -> dict:
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return {}


def record(path: Path, row: str, job: str, today: dt.date, days: int) -> dict:
    data = load(path)
    data[row] = {"job": job, "created": today.isoformat(), "expires": (today + dt.timedelta(days=days)).isoformat()}
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, indent=2) + "\n", encoding="utf-8")
    return data[row]


def status(crons_md: Path, path: Path, today: dt.date, renew_days: int) -> list[dict]:
    data = load(path)
    out = []
    for row in rows(crons_md):
        rec = data.get(row)
        if not rec:
            out.append({"row": row, "action": "missing"})
            continue
        left = (dt.date.fromisoformat(rec["expires"]) - today).days
        out.append({"row": row, "job": rec["job"], "expires": rec["expires"],
                    "action": "renew" if left <= renew_days else ""})
    return out


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("cmd", nargs="?", default="show", choices=["show", "record"])
    ap.add_argument("row", nargs="?")
    ap.add_argument("job", nargs="?")
    ap.add_argument("--days", type=int, default=EXPIRY_DAYS)
    ap.add_argument("--renew-days", type=int, default=2)
    a = ap.parse_args(argv)
    today = dt.date.today()
    crons_md = project.ROOT / "infinite-source" / "CRONS.md"
    if a.cmd == "record":
        if not a.row or not a.job:
            ap.error("record needs <row> <job id>")
        if a.row not in rows(crons_md):
            print(f"crons: no row {a.row!r} in infinite-source/CRONS.md; rows: {', '.join(rows(crons_md))}")
            return 2
        rec = record(state_file(), a.row, a.job, today, a.days)
        print(f"crons: {a.row} is job {rec['job']}, expires {rec['expires']}")
        return 0
    for s in status(crons_md, state_file(), today, a.renew_days):
        if s["action"] == "missing":
            print(f"{s['row']}: missing (create it from infinite-source/CRONS.md, then record it)")
        else:
            print(f"{s['row']}: job {s['job']}, expires {s['expires']}" + ("  RENEW" if s["action"] else ""))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
