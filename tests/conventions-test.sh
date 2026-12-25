#!/usr/bin/env bash
set -euo pipefail
root="$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)"
gate="$root/scripts/check-conventions.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

expect_fail() {
  local diagnostic=$1
  shift
  local output
  if output=$("$@" 2>&1); then
    printf 'Expected failure containing %s\n' "$diagnostic" >&2
    return 1
  fi
  grep -Fq "$diagnostic" <<< "$output"
}

exported="$tmp/exported"
mkdir -p "$exported/templates/common" "$exported/vendor/foo"
expect_fail 'regular root AGENTS.md' bash "$gate" "$exported"
ln -s missing "$exported/AGENTS.md"
expect_fail 'regular root AGENTS.md' bash "$gate" "$exported"
rm "$exported/AGENTS.md"
touch "$exported/AGENTS.md" "$exported/templates/common/AGENTS.md" "$exported/vendor/foo/CLAUDE.md"
bash "$gate" --allow-starter "$exported"
expect_fail 'templates/common/AGENTS.md' bash "$gate" "$exported"
mkdir -p "$exported/docs examples/.cursor/rules/deep" "$exported/docs examples/nested/.clinerules"
for file in 'AGENTS.md' 'CLAUDE.md' 'GEMINI.md' 'AGENTS.override.md' '.cursorrules' '.windsurfrules' '.clinerules' '.cursor/rules/deep/policy.mdc' 'nested/.clinerules/style.md'; do
  touch "$exported/docs examples/$file"
  expect_fail "$file" bash "$gate" --allow-starter "$exported"
  rm "$exported/docs examples/$file"
done

checkout="$tmp/checkout"
git init -q "$checkout"
touch "$checkout/AGENTS.md" "$checkout/CLAUDE.md"
git -C "$checkout" add AGENTS.md
git -C "$checkout" -c user.name=Test -c user.email=test@example.invalid -c commit.gpgsign=false commit -qm fixture
git -C "$checkout" rm --cached -q AGENTS.md
expect_fail 'regular root AGENTS.md' bash "$gate" "$checkout"
git -C "$checkout" add AGENTS.md
rm "$checkout/AGENTS.md"
ln -s missing "$checkout/AGENTS.md"
git -C "$checkout" add AGENTS.md
rm "$checkout/AGENTS.md"
touch "$checkout/AGENTS.md"
expect_fail 'regular root AGENTS.md' bash "$gate" "$checkout"
git -C "$checkout" add AGENTS.md
bash "$gate" "$checkout"
git -C "$checkout" add CLAUDE.md
expect_fail 'CLAUDE.md' bash "$gate" "$checkout"
audit=$("$root/scripts/audit-repos.sh" --json --repo "$checkout")
grep -Fq 'forbidden:CLAUDE.md' <<< "$audit"
git -C "$checkout" rm -q -f CLAUDE.md
mkdir -p "$checkout/generated/runtime"
touch "$checkout/generated/runtime/AGENTS.md"
bash "$gate" "$checkout"
git -C "$checkout" add generated/runtime/AGENTS.md
expect_fail 'generated/runtime/AGENTS.md' bash "$gate" "$checkout"
git -C "$checkout" rm -q -f generated/runtime/AGENTS.md
mkdir -p "$checkout/src"
printf '// unnecessary comment\nexport {};\n' > "$checkout/src/lib.ts"
expect_fail 'comment budget exceeded' bash "$gate" "$checkout"
rm "$checkout/src/lib.ts"
printf '/%s/example/project\n' Users > "$checkout/record.txt"
git -C "$checkout" add record.txt
expect_fail 'machine-specific user path' bash "$gate" "$checkout"

for stack in go-cli typescript; do
  proj="example-$stack"
  bash "$root/scripts/new-project.sh" "$stack" "$proj" "$tmp" > /dev/null
  test -f "$tmp/$proj/scripts/check-agent-entrypoint.sh"
  if [ "$stack" = "go-cli" ]; then
    test ! -e "$tmp/$proj/go.mod.tmpl"
    grep -qx "module github.com/thedavidweng/$proj" "$tmp/$proj/go.mod"
  fi
  bash "$tmp/$proj/scripts/check-conventions.sh" "$tmp/$proj"
  mkdir -p "$tmp/$proj/.cursor/rules"
  touch "$tmp/$proj/.cursor/rules/conflict.mdc"
  git -C "$tmp/$proj" add -f .cursor/rules/conflict.mdc
  expect_fail 'conflict.mdc' bash "$tmp/$proj/scripts/check-conventions.sh" "$tmp/$proj"
done

pins="$tmp/pins"
arbitre_pin=$(sed -n 's/^"github:jdx\/arbitre" = "\(.*\)"$/\1/p' "$root/mise.toml")
for item in "current:github:jdx/arbitre:$arbitre_pin" old-a:github:jdx/arbitre:0.0.1 old-b:github:jdx/arbitre:0.0.1 legacy:aqua:jdx/jactionlint:2.7.1; do
  name=${item%%:*}
  tool=${item#*:}
  mkdir -p "$pins/$name"
  git init -q "$pins/$name"
  touch "$pins/$name/AGENTS.md"
  printf '"%s" = "%s"\n' "${tool%:*}" "${item##*:}" > "$pins/$name/mise.toml"
  git -C "$pins/$name" add AGENTS.md mise.toml
done
pins_audit=$("$root/scripts/audit-repos.sh" --json "$pins")
test "$(grep -Fc "pin-drift:arbitre(0.0.1!=$arbitre_pin)" <<< "$pins_audit")" = 2
test "$(grep -Fc 'pin-drift:' <<< "$pins_audit")" = 2
test "$(grep -Fc 'legacy:jactionlint' <<< "$pins_audit")" = 1

mkdir -p "$checkout/.github/workflows"
printf 'jobs:\n  a:\n    uses: $/.github/workflows/b.yml\n' > "$checkout/.github/workflows/a.yml"
audit=$("$root/scripts/audit-repos.sh" --json --repo "$checkout")
if grep -Fq 'unpinned:workflow-actions' <<< "$audit"; then exit 1; fi
printf 'jobs:\n  a:\n    uses: owner/repo@v1\n' > "$checkout/.github/workflows/a.yml"
audit=$("$root/scripts/audit-repos.sh" --json --repo "$checkout")
grep -Fq 'unpinned:workflow-actions' <<< "$audit"
