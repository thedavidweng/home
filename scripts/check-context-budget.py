#!/usr/bin/env python3
"""Fail when always-loaded agent context exceeds context-budget.txt, or when a limit is raised."""

import re
import subprocess
import sys
from pathlib import Path


def parse(text):
    return {path: int(limit) for limit, path in (line.split() for line in text.splitlines() if line)}


def skill_listing_size(skills):
    total = 0
    for skill in skills.glob("*/SKILL.md"):
        front = re.match(r"---\n(.*?)\n---", skill.read_text(encoding="utf-8"), re.S)[1]
        if not re.search(r"^disable-model-invocation:\s*true", front, re.M):
            total += len(re.search(r"^description:\s*(.*?)(?=\n[\w-]+:|\Z)", front, re.M | re.S)[1].encode())
    return total


def main(root):
    limits = parse((root / "context-budget.txt").read_text())
    failures = []
    for name, limit in limits.items():
        path = Path(name).expanduser() if name.startswith("~") else root / name
        if name.startswith("~") and not path.exists():
            continue
        size = skill_listing_size(path) if path.is_dir() else path.stat().st_size
        print(f"{name}: {size}/{limit} bytes")
        if size > limit:
            failures.append(f"{name} is {size} bytes, limit {limit}: move or trim content, do not raise the limit")
    # A shallow CI checkout has no origin/main; the pre-push hook covers this check.
    base = subprocess.run(
        ["git", "-C", root, "show", "origin/main:context-budget.txt"], capture_output=True, text=True
    )
    if base.returncode == 0:
        for name, limit in parse(base.stdout).items():
            if limits.get(name, limit + 1) > limit:
                failures.append(f"limit for {name} was raised or removed (origin/main: {limit})")
    for failure in failures:
        print(f"FAIL: {failure}", file=sys.stderr)
    return bool(failures)


if __name__ == "__main__":
    sys.exit(main(Path(sys.argv[1] if len(sys.argv) > 1 else ".")))
