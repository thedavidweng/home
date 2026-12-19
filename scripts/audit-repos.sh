#!/usr/bin/env bash
set -euo pipefail

JSON_MODE=0
SINGLE_REPO=""
OWNER=""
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
    --owner)
      [ $# -ge 2 ] || { echo "ERROR: --owner requires a username" >&2; exit 1; }
      OWNER="$2"
      shift 2
      ;;
    -h|--help)
      echo "Usage: $0 [--json] [--owner <user>] [--repo <path> | <workspace-dir>]"
      exit 0
      ;;
    *)
      WORKSPACE="$1"
      shift
      ;;
  esac
done

SCRIPT_DIR="$(CDPATH='' cd -- "$(dirname "$0")" && pwd)"
python3 - "$JSON_MODE" "$SINGLE_REPO" "$OWNER" "$WORKSPACE" "$SCRIPT_DIR" <<'PY'
import json
import os
import re
import subprocess
import sys
from collections import Counter

json_mode = sys.argv[1] == "1"
single_repo = sys.argv[2]
owner_arg = sys.argv[3].lower()
workspace = sys.argv[4]
script_dir = sys.argv[5]

IGNORE_DIRS = {
    "node_modules", ".venv", "venv", "dist", "build", "target",
    "fork", "forks", "any2jb-work", "personal", "s20u-ghostlock",
    ".worktrees", "worktrees", ".git", "vendor", "Pods", ".cache",
}
WORKSPACE_ALLOWED_NON_GIT = {".DS_Store", ".agents", "fork", "forks"}
KEBAB_RE = re.compile(r"^[a-z0-9]+(-[a-z0-9]+)*$")
USES_RE = re.compile(r"^\s*(?:-\s*)?uses:\s*([^\s#]+)")
SHA_RE = re.compile(r"@[0-9a-f]{40}$")
MISE_PIN_RES = {
    "hk": re.compile(r'^hk\s*=\s*"([^"]+)"', re.MULTILINE),
    "jactionlint": re.compile(r'^"aqua:jdx/jactionlint"\s*=\s*"([^"]+)"', re.MULTILINE),
    "arbitre": re.compile(r'^"github:jdx/arbitre"\s*=\s*"([^"]+)"', re.MULTILINE),
    "zizmor": re.compile(r'^zizmor\s*=\s*"([^"]+)"', re.MULTILINE),
}
MISE_ACTION_RE = re.compile(r"^\s*(?:-\s*)?uses:\s*jdx/mise-action@([0-9a-f]{40})", re.MULTILINE)

def normalize_remote(url):
    url = url.strip()
    if url.startswith("git@github.com:"):
        url = "https://github.com/" + url[len("git@github.com:"):]
    if url.endswith(".git"):
        url = url[:-4]
    return url.lower()

def remote_owner(norm_url):
    m = re.match(r"^https?://[^/]+/([^/]+)/[^/]+$", norm_url)
    return m.group(1) if m else ""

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

def scan_tool_pins(path):
    pins = {}
    mise_path = os.path.join(path, "mise.toml")
    if os.path.isfile(mise_path):
        with open(mise_path, "r", encoding="utf-8", errors="ignore") as fh:
            mise_text = fh.read()
        for tool, pattern in MISE_PIN_RES.items():
            match = pattern.search(mise_text)
            if match:
                pins[tool] = match.group(1)
    wf_dir = os.path.join(path, ".github", "workflows")
    if os.path.isdir(wf_dir):
        for fname in sorted(os.listdir(wf_dir)):
            if not (fname.endswith(".yml") or fname.endswith(".yaml")):
                continue
            with open(os.path.join(wf_dir, fname), "r", encoding="utf-8", errors="ignore") as fh:
                match = MISE_ACTION_RE.search(fh.read())
            if match:
                pins["jdx/mise-action"] = match.group(1)
                break
    return pins

def apply_pin_drift(results):
    tool_values = {}
    for result in results:
        for tool, value in result.pop("_pins", {}).items():
            tool_values.setdefault(tool, {})[result["repo"]] = value
    for tool in ("hk", "jactionlint", "arbitre", "zizmor", "jdx/mise-action"):
        values_by_repo = tool_values.get(tool, {})
        counts = Counter(values_by_repo.values())
        if len(counts) < 2:
            continue
        highest = max(counts.values())
        canonical = sorted((value for value, count in counts.items() if count == highest), reverse=True)[0]
        for result in results:
            value = values_by_repo.get(result["repo"])
            if value and value != canonical:
                result["drifts"].append(f"pin-drift:{tool}({value}!={canonical})")
                result["status"] = "DRIFT"

def audit_repo(path):
    path = os.path.abspath(path)
    name = os.path.basename(path)
    drifts = []

    if not KEBAB_RE.match(name) and not name.endswith(".github.io"):
        drifts.append("naming:not-kebab-case")

    checker = ["bash", os.path.join(script_dir, "check-agent-entrypoint.sh")]
    if os.path.realpath(path) == os.path.realpath(os.path.join(script_dir, "..")):
        checker.append("--allow-starter")
    result = subprocess.run([*checker, path], capture_output=True, text=True)
    if result.returncode:
        details = result.stderr.splitlines() or ["could not run entrypoint checker"]
        for detail in details:
            prefix, _, rule = detail.partition(": ")
            if detail == "FAIL: expected a regular root AGENTS.md":
                drifts.append("missing:AGENTS.md")
            elif prefix == "FAIL" and rule.startswith(("competing agent rules: ", "competing agent instructions: ")):
                drifts.append("forbidden:" + rule.split(": ", 1)[1])
            else:
                drifts.append(f"agents:{detail}")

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
        dirty = subprocess.check_output(
            ["git", "-C", path, "status", "--porcelain"],
            stderr=subprocess.DEVNULL,
        ).decode().strip()
        if dirty:
            drifts.append("git:dirty")
        behind = subprocess.check_output(
            ["git", "-C", path, "rev-list", "--count", "HEAD..@{u}"],
            stderr=subprocess.DEVNULL,
        ).decode().strip()
        if behind.isdigit() and int(behind) > 0:
            drifts.append(f"git:behind({behind})")
    except Exception:
        pass

    return {
        "repo": name,
        "status": "PASS" if not drifts else "DRIFT",
        "drifts": drifts,
        "_pins": scan_tool_pins(path),
    }

def audit_workspace(root, owner_override):
    root = os.path.abspath(root)
    issues = []
    remote_map = {}
    owners = Counter()
    top_repos = []

    for entry in sorted(os.listdir(root)):
        if entry in WORKSPACE_ALLOWED_NON_GIT:
            continue
        p = os.path.join(root, entry)
        if not os.path.isdir(p):
            issues.append(f"stray:file:{entry}")
            continue
        if not os.path.exists(os.path.join(p, ".git")):
            issues.append(f"stray:non-git-dir:{entry}")
            continue
        try:
            rem = subprocess.check_output(
                ["git", "-C", p, "remote", "get-url", "origin"],
                stderr=subprocess.DEVNULL,
            ).decode().strip()
        except Exception:
            rem = ""
        norm = normalize_remote(rem) if rem else ""
        if norm:
            remote_map.setdefault(norm, []).append(entry)
            o = remote_owner(norm)
            if o:
                owners[o] += 1
        top_repos.append((entry, norm))

    dominant_owner = owner_override or (owners.most_common(1)[0][0] if owners else "")
    for norm, names in sorted(remote_map.items()):
        if len(names) > 1:
            issues.append(f"duplicate:remote:{','.join(names)} -> {norm}")
    if dominant_owner:
        for entry, norm in top_repos:
            o = remote_owner(norm)
            if o and o != dominant_owner:
                issues.append(f"misplaced:non-own-repo:{entry} ({norm} belongs in fork/)")
    return issues

if single_repo:
    results = [audit_repo(single_repo)]
    apply_pin_drift(results)
    if json_mode:
        print(json.dumps(results, indent=2))
    else:
        r = results[0]
        detail = "-" if not r["drifts"] else ", ".join(r["drifts"])
        print(f"Audited 1 repos: {1 if r['status'] == 'PASS' else 0} PASS, {0 if r['status'] == 'PASS' else 1} DRIFT")
        print(f"{r['status']:5} | {r['repo']:28} | {detail}")
    sys.exit(0)

results = [audit_repo(p) for p in find_repos(workspace)]
apply_pin_drift(results)
ws_issues = audit_workspace(workspace, owner_arg)

if json_mode:
    print(json.dumps({"repos": results, "workspace_issues": ws_issues}, indent=2))
else:
    passed = sum(1 for r in results if r["status"] == "PASS")
    print(f"Audited {len(results)} repos: {passed} PASS, {len(results) - passed} DRIFT")
    for r in results:
        detail = "-" if not r["drifts"] else ", ".join(r["drifts"])
        print(f"{r['status']:5} | {r['repo']:28} | {detail}")
    print(f"\nWorkspace hygiene ({len(ws_issues)} issues):")
    if not ws_issues:
        print("  CLEAN")
    else:
        for issue in ws_issues:
            print(f"  - {issue}")
PY
