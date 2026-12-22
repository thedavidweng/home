#!/usr/bin/env bash
set -euo pipefail
stack=$1
root="$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

bash "$root/scripts/new-project.sh" "$stack" "example-$stack" "$tmp" > /dev/null
cd "$tmp/example-$stack"
mise trust -q .
mise install
case "$stack" in
  go-cli) mise exec -- go mod tidy ;;
  typescript) mise exec -- bun install ;;
esac
git add -A
mise exec -- hk validate
mise run gate
git diff --exit-code
