#!/usr/bin/env bash
set -euo pipefail

JSON_MODE=0
SINGLE_REPO=""
WORKSPACE=".."

while [ $# -gt 0 ]; do
  case "$1" in
    --json)
      JSON_MODE=1
      shift
      ;;
    --repo)
      [ $# -ge 2 ] || { echo "ERROR: --repo requires a path" >&2; exit 1; }
      SINGLE_REPO="$2"
      shift 2
      ;;
    -h|--help)
      echo "Usage: $0 [--json] [--repo <path> | <workspace-dir>]"
      exit 0
      ;;
    *)
      WORKSPACE="$1"
      shift
      ;;
  esac
done

python3 - "$JSON_MODE" "$SINGLE_REPO" "$WORKSPACE" <<'PY'
import json
import os
import re
import subprocess
import sys

json_mode = sys.argv[1] == "1"
single_repo = sys.argv[2]
workspace = sys.argv[3]

IGNORE_DIRS = {
    "node_modules", ".venv", "venv", "dist", "build", "target",
    "fork", "forks", "any2jb-work", "personal", "s20u-ghostlock",
    ".worktrees", "worktrees", ".git", "vendor", "Pods", ".cache",
}
KEBAB_RE = re.compile(r"^[a-z0-9]+(-[a-z0-9]+)*$")
USES_RE = re.compile(r"^\s*(?:-\s*)?uses:\s*([^\s#]+)")
SHA_RE = re.compile(r"@[0-9a-f]{40}$")
FORBIDDEN_AGENT_FILES = ["CLAUDE.md", "GEMINI.md", ".cursorrules", ".windsurfrules", ".clinerules"]

def find_repos(root):
    repos = []
    root = os.path.abspath(root)
    for dirpath, dirnames, filenames in os.walk(root):
        if ".git" in dirnames or ".git" in filenames:
            repos.append(dirpath)
            if dirpath != root:
                dirnames[:] = []
                continue
        dirnames[:] = sorted(d for d in dirnames if d not in IGNORE_DIRS and not d.startswith("."))
    return sorted(repos, key=lambda p: os.path.basename(p).lower())

def audit_repo(path):
    path = os.path.abspath(path)
    name = os.path.basename(path)
    drifts = []

    if not KEBAB_RE.match(name):
        drifts.append("naming:not-kebab-case")

    if not os.path.isfile(os.path.join(path, "AGENTS.md")):
        drifts.append("missing:AGENTS.md")

    for f in FORBIDDEN_AGENT_FILES:
        if os.path.exists(os.path.join(path, f)):
            drifts.append(f"forbidden:{f}")

    if os.path.exists(os.path.join(path, "CONTEXT.md")):
        drifts.append("legacy:CONTEXT.md")

    mise_path = os.path.join(path, "mise.toml")
    dot_mise_path = os.path.join(path, ".mise.toml")
    if os.path.isfile(dot_mise_path) and not os.path.isfile(mise_path):
        drifts.append("legacy:.mise.toml")
    elif not os.path.isfile(mise_path):
        drifts.append("missing:mise.toml")
    else:
        with open(mise_path, "r", encoding="utf-8", errors="ignore") as fh:
            if "[tasks.gate]" not in fh.read():
                drifts.append("missing:tasks.gate")

    if not os.path.isfile(os.path.join(path, "hk.pkl")):
        drifts.append("missing:hk.pkl")

    if not os.path.isfile(os.path.join(path, ".editorconfig")):
        drifts.append("missing:.editorconfig")

    dep_path = os.path.join(path, ".github", "dependabot.yml")
    if not os.path.isfile(dep_path):
        drifts.append("missing:dependabot.yml")
    else:
        with open(dep_path, "r", encoding="utf-8", errors="ignore") as fh:
            if "cooldown:" not in fh.read():
                drifts.append("missing:dependabot-cooldown")

    wf_dir = os.path.join(path, ".github", "workflows")
    if not os.path.isfile(os.path.join(wf_dir, "workflow-lint.yml")):
        drifts.append("missing:workflow-lint.yml")

    if os.path.isdir(wf_dir):
        unpinned = False
        for fname in sorted(os.listdir(wf_dir)):
            if not (fname.endswith(".yml") or fname.endswith(".yaml")):
                continue
            with open(os.path.join(wf_dir, fname), "r", encoding="utf-8", errors="ignore") as fh:
                for line in fh:
                    stripped = line.lstrip()
                    if stripped.startswith("#"):
                        continue
                    m = USES_RE.match(line)
                    if m:
                        ref = m.group(1).strip("'\"")
                        if ref.startswith("./") or ref.startswith("docker://"):
                            continue
                        if not SHA_RE.search(ref):
                            unpinned = True
                            break
            if unpinned:
                break
        if unpinned:
            drifts.append("unpinned:workflow-actions")

    try:
        branches = subprocess.check_output(
            ["git", "-C", path, "branch", "--format=%(refname:short)"],
            stderr=subprocess.DEVNULL,
        ).decode().splitlines()
        if len(branches) > 1:
            drifts.append(f"git:extra-branches({len(branches)})")
        worktrees = subprocess.check_output(
            ["git", "-C", path, "worktree", "list"],
            stderr=subprocess.DEVNULL,
        ).decode().splitlines()
        if len(worktrees) > 1:
            drifts.append(f"git:extra-worktrees({len(worktrees)})")
    except Exception:
        pass

    return {
        "repo": name,
        "status": "PASS" if not drifts else "DRIFT",
        "drifts": drifts,
    }

targets = [single_repo] if single_repo else find_repos(workspace)
results = [audit_repo(p) for p in targets]

if json_mode:
    print(json.dumps(results, indent=2))
else:
    passed = sum(1 for r in results if r["status"] == "PASS")
    print(f"Audited {len(results)} repos: {passed} PASS, {len(results) - passed} DRIFT")
    for r in results:
        detail = "-" if not r["drifts"] else ", ".join(r["drifts"])
        print(f"{r['status']:5} | {r['repo']:28} | {detail}")
PY
