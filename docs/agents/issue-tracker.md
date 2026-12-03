# Issue Tracker: GitHub

- Tracker: GitHub Issues via `gh` CLI (inferred from `git remote -v`).
- Pull requests as a request surface: **no**.
- Native media attachments:

```sh
gh pr create --attach './before.png#Before' --attach './after.png#After'
gh pr comment <number> --attach './fix.png#Verified'
gh issue create --attach './repro.png#Error state'
```
