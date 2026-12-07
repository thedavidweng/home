#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "Usage: $0 <go-cli|typescript> <kebab-case-name> [target-parent-dir]" >&2
  exit 1
}

[ $# -ge 2 ] && [ $# -le 3 ] || usage

STACK="$1"
NAME="$2"
PARENT_DIR="${3:-..}"

case "$STACK" in
  go-cli|typescript) ;;
  *)
    echo "ERROR: unsupported stack '$STACK' (expected go-cli or typescript)" >&2
    exit 1
    ;;
esac

if [[ ! "$NAME" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]]; then
  echo "ERROR: project name '$NAME' must be kebab-case (^[a-z0-9]+(-[a-z0-9]+)*$)" >&2
  exit 1
fi

HOME_DIR="$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)"
mkdir -p "$PARENT_DIR"
PARENT_ABS="$(CDPATH='' cd -- "$PARENT_DIR" && pwd)"
TARGET_DIR="$PARENT_ABS/$NAME"

if [ -e "$TARGET_DIR" ]; then
  echo "ERROR: target already exists: $TARGET_DIR" >&2
  exit 1
fi

mkdir -p "$TARGET_DIR/.github/workflows"

cp "$HOME_DIR/configs/.editorconfig" "$TARGET_DIR/.editorconfig"
cp "$HOME_DIR/configs/.gitignore" "$TARGET_DIR/.gitignore"
cp "$HOME_DIR/configs/hk.pkl" "$TARGET_DIR/hk.pkl"
mkdir -p "$TARGET_DIR/scripts"
cp "$HOME_DIR/scripts/check-agent-entrypoint.sh" "$HOME_DIR/scripts/check-conventions.sh" "$TARGET_DIR/scripts/"
cp "$HOME_DIR/configs/dependabot.yml" "$TARGET_DIR/.github/dependabot.yml"

cp -R "$HOME_DIR/templates/common/." "$TARGET_DIR/"
mkdir -p "$TARGET_DIR/docs/agents"
cp -R "$HOME_DIR/docs/agents/." "$TARGET_DIR/docs/agents/"
cp -R "$HOME_DIR/templates/$STACK/." "$TARGET_DIR/"

if [ "$STACK" = "go-cli" ]; then
  cp "$HOME_DIR/configs/.golangci.yml" "$TARGET_DIR/.golangci.yml"
  mv "$TARGET_DIR/cmd/__PROJECT__" "$TARGET_DIR/cmd/$NAME"
  # Stored as go.mod.tmpl: the placeholder module path is not a valid go.mod,
  # and GitHub's dependency graph fails to parse it in this repository.
  mv "$TARGET_DIR/go.mod.tmpl" "$TARGET_DIR/go.mod"
  cat >> "$TARGET_DIR/.github/dependabot.yml" <<'EOF'
  - package-ecosystem: "gomod"
    directory: "/"
    schedule:
      interval: "weekly"
    commit-message:
      prefix: "chore(deps)"
    cooldown:
      default-days: 7
EOF
elif [ "$STACK" = "typescript" ]; then
  cat >> "$TARGET_DIR/.github/dependabot.yml" <<'EOF'
  - package-ecosystem: "npm"
    directory: "/"
    schedule:
      interval: "weekly"
    commit-message:
      prefix: "chore(deps)"
    cooldown:
      default-days: 7
EOF
fi

while IFS= read -r -d '' file; do
  if grep -q '{{PROJECT_NAME}}' "$file"; then
    PROJECT_NAME="$NAME" python3 - "$file" <<'PY'
import os, sys
p = sys.argv[1]
name = os.environ["PROJECT_NAME"]
with open(p, "r", encoding="utf-8") as f:
    text = f.read()
with open(p, "w", encoding="utf-8") as f:
    f.write(text.replace("{{PROJECT_NAME}}", name))
PY
  fi
done < <(find "$TARGET_DIR" -type f -print0)

git -C "$TARGET_DIR" init -b main >/dev/null

echo "Created $TARGET_DIR ($STACK)"
echo "Next:"
echo "  cd \"$TARGET_DIR\""
echo "  mise trust && mise install"
if [ "$STACK" = "go-cli" ]; then
  echo "  go mod tidy"
else
  echo "  bun install"
fi
echo "  mise run gate"
echo "  npx skills add mattpocock/skills -a codex   # add emilkowalski/skills for UI projects"
echo "  mkdir -p .claude && ln -sfn ../.agents/skills .claude/skills"
echo "  gh repo create thedavidweng/$NAME --public --source . --remote origin"
echo "  for l in needs-triage needs-info ready-for-agent ready-for-human wontfix; do gh label create \"\$l\"; done"
