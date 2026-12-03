"""Shared settings for the Infinite Source tools and hooks: the repo root, infinite-source/project.json, and where runtime files go.

Runtime files (logs, scratch folders) live outside the repo, under ~/.infinite-source/<slug>/ (INFINITE_SOURCE_HOME overrides ~/.infinite-source).
"""
from __future__ import annotations

import json
import os
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
CONFIG = ROOT / "infinite-source" / "project.json"


def config(root: Path = ROOT) -> dict:
    try:
        return json.loads((root / "infinite-source" / "project.json").read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return {}


def slug(cfg: dict | None = None) -> str:
    cfg = config() if cfg is None else cfg
    return cfg.get("slug") or re.sub(r"[^a-z0-9]+", "-", ROOT.name.lower()).strip("-")


def runtime_home(cfg: dict | None = None) -> Path:
    base = Path(os.environ.get("INFINITE_SOURCE_HOME") or Path.home() / ".infinite-source")
    return base / slug(cfg)


def scratch_root(cfg: dict | None = None) -> Path:
    return runtime_home(cfg) / "scratch"


def claude_projects_glob(root: Path = ROOT) -> str:
    """Where Claude Code stores this repo's transcripts (worktrees included)."""
    mangled = re.sub(r"[^A-Za-z0-9]", "-", str(root))
    return str(Path.home() / ".claude" / "projects" / (mangled + "*"))
