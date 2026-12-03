# Issue Tracker: GitHub

Issues and specs for this repository live in GitHub Issues. Use the `gh` CLI for all operations.

## Conventions

- **Create an issue**: `gh issue create --title "..." --body "..."` (use a heredoc for multi-line bodies).
- **Read an issue**: `gh issue view <number> --comments`
- **List issues**: `gh issue list --state open --json number,title,body,labels`
- **Comment**: `gh issue comment <number> --body "..."`
- **Labels**: `gh issue edit <number> --add-label "..."` / `--remove-label "..."`
- **Close**: `gh issue close <number> --comment "..."`

Infer the repository from `git remote -v`; `gh` resolves it automatically inside a clone.

## Pull requests as a triage surface

**PRs as a request surface: no.**

## Wayfinding operations

Used when tracking multi-step discovery or delivery with a `wayfinder:map` issue:

- **Map**: one issue labelled `wayfinder:map` holding Notes, Decisions-so-far, and Fog.
- **Child ticket**: linked as a GitHub sub-issue when available, otherwise listed in the map task list with `Part of #<map>` in the child body. Labels: `wayfinder:research`, `wayfinder:prototype`, `wayfinder:grilling`, or `wayfinder:task`.
- **Blocking**: native issue dependencies when available, otherwise `Blocked by: #<n>` in the child body.
- **Claim**: `gh issue edit <n> --add-assignee @me`
- **Resolve**: comment the verified outcome, close the child issue, and append a pointer on the map.
