#!/usr/bin/env bash
set -euo pipefail
root="$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
check() { python3 "$root/scripts/check-context-budget.py" "$tmp" 2>&1; }
expect_fail() {
  local output
  if output=$(check); then
    printf 'Expected failure containing %s\n' "$1" >&2
    return 1
  fi
  grep -Fq "$1" <<< "$output"
}

git init -q "$tmp"
mkdir -p "$tmp/skills/a" "$tmp/skills/b"
printf '12345' > "$tmp/AGENTS.md"
printf -- '---\nname: a\ndescription: 1234567890\n---\n' > "$tmp/skills/a/SKILL.md"
printf -- '---\nname: b\ndescription: hidden\ndisable-model-invocation: true\n---\n' > "$tmp/skills/b/SKILL.md"
printf '5 AGENTS.md\n10 skills\n' > "$tmp/context-budget.txt"
check > /dev/null
git -C "$tmp" add .
git -C "$tmp" -c user.name=Test -c user.email=test@example.invalid -c commit.gpgsign=false commit -qm fixture
git -C "$tmp" update-ref refs/remotes/origin/main HEAD
printf '123456' > "$tmp/AGENTS.md"
expect_fail 'AGENTS.md is 6 bytes, limit 5'
printf '6 AGENTS.md\n10 skills\n' > "$tmp/context-budget.txt"
expect_fail 'limit for AGENTS.md was raised or removed'
printf '5' > "$tmp/AGENTS.md"
printf '5 AGENTS.md\n9 skills\n' > "$tmp/context-budget.txt"
expect_fail 'skills is 10 bytes, limit 9'
printf '4 AGENTS.md\n10 skills\n' > "$tmp/context-budget.txt"
check > /dev/null
