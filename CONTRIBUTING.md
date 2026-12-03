# Contributing and Workflow

Personal operating procedure across all repositories.

## Branch and PR Lifecycle

1. Sync `main` before starting: `git switch main && git pull --ff-only`, then create a short-lived branch (`feat/<topic>`, `fix/<topic>`, `chore/<topic>`).
2. Commit and push incrementally in small logical slices using Conventional Commits (`feat:`, `fix:`, `refactor:`, `docs:`, `ci:`, `chore:`) with module scopes (`feat(cli): ...`).
3. Keep `mise run gate` green locally (`pre-push` enforces this via `hk`).
4. Open a PR with a concise summary of what changed and how it was verified. Attach screenshots or recordings for UI changes using `gh pr create --attach '<file>#<alt>'` (or `gh pr comment <n> --attach '<file>#<alt>'`).
5. After merge, clean up immediately:
   ```sh
   git switch main
   git pull --ff-only
   git branch -d <branch>
   git push origin --delete <branch>
   git worktree prune
   ```

## Releases

- Releases are automated by `release-please` from Conventional Commits on `main`.
- Never bump versions or edit `CHANGELOG.md` manually.

## Issue Triage Labels

Every repository uses the five canonical triage roles documented in [docs/agents/triage-labels.md](docs/agents/triage-labels.md): `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`.

## Naming and Drift Remediation

- New repositories, CLI commands, and documentation files use `kebab-case`.
- Legacy repositories that drift from [docs/standards.md](docs/standards.md) are flagged by `./scripts/audit-repos.sh` and migrated incrementally without breaking published install paths.
