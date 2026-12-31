#!/usr/bin/env bash
# Merge pull requests one at a time, each tested on top of the current base.
# GitHub's merge queue needs an organization; these repositories belong to a user.
# Read the review comments first: this script checks only CI.
# Usage: merge-queue.sh <owner/repo> <pr>...
set -euo pipefail

repo=${1:?usage: merge-queue.sh <owner/repo> <pr>...}
shift
[ $# -gt 0 ] || { echo "usage: merge-queue.sh <owner/repo> <pr>..." >&2; exit 2; }
poll=${MERGE_QUEUE_POLL_SECONDS:-20}
skipped=0

# Prints pass, fail or pending. No checks yet counts as pending.
checks() {
  gh pr checks "$1" -R "$repo" --json bucket --jq '
    map(.bucket) | if length == 0 or any(. == "pending") then "pending"
    elif any(. == "fail" or . == "cancel") then "fail" else "pass" end' 2>/dev/null || echo pending
}

head_of() { gh pr view "$1" -R "$repo" --json headRefOid --jq .headRefOid 2>/dev/null; }

# Every command that can fail needs its own `||`: `merge` runs in an `if`, where Bash ignores `set -e`.
merge() {
  local pr=$1 state draft base head title behind result previous updated deadline=$((SECONDS + 5400))
  IFS=$'\t' read -r state draft base head title < <(gh pr view "$pr" -R "$repo" \
    --json state,isDraft,baseRefName,headRefOid,title --jq '[.state, .isDraft, .baseRefName, .headRefOid, .title] | @tsv' 2>/dev/null)
  [ "$state" = OPEN ] && [ "$draft" = false ] && [ -n "$head" ] || { echo "not an open, ready pull request"; return 1; }

  # The base can move while the checks run. Then the tested files are not the merged files, so start again.
  while true; do
    behind=$(gh api "repos/$repo/compare/$base...$head" --jq .behind_by 2>/dev/null) && [ -n "$behind" ] ||
      { echo "cannot compare with $base"; return 1; }
    if [ "$behind" != 0 ]; then
      gh pr update-branch "$pr" -R "$repo" >/dev/null 2>&1 || { echo "conflicts with $base"; return 1; }
      while updated=$(head_of "$pr"); [ -z "$updated" ] || [ "$updated" = "$head" ]; do
        [ $SECONDS -lt $deadline ] || { echo "the branch update timed out"; return 1; }
        sleep 2
      done
      head=$updated
    elif [ -n "${result:-}" ]; then
      break
    fi

    # Two equal results in a row: checks register one by one after a push.
    previous=""
    while result=$(checks "$pr"); [ "$result" = pending ] || [ "$result" != "$previous" ]; do
      [ $SECONDS -lt $deadline ] || { echo "checks timed out"; return 1; }
      previous=$result
      sleep "$poll"
    done
    [ "$result" = pass ] || { echo "a check failed"; return 1; }
  done

  gh pr merge "$pr" -R "$repo" --squash --match-head-commit "$head" --subject "$title (#$pr)" --body "" >/dev/null 2>&1 ||
    { echo "GitHub refused the merge"; return 1; }
}

for pr in "$@"; do
  if reason=$(merge "$pr"); then
    echo "#$pr merged"
  else
    echo "#$pr skipped: $reason"
    skipped=1
  fi
done
exit "$skipped"
