# Contributing

Workflow rules live in [docs/standards.md](docs/standards.md) and triage labels in [docs/agents/triage-labels.md](docs/agents/triage-labels.md).

```sh
git switch main && git pull --ff-only
git switch -c feat/<topic>
# commit and push small logical slices; `hk` runs `mise run gate` on pre-push
gh pr create --attach './after.png#Verified UI'
```

After merge:

```sh
git switch main && git pull --ff-only
git branch -d feat/<topic> && git push origin --delete feat/<topic>
git worktree prune
```
