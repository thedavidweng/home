# {{PROJECT_NAME}}

- Toolchain and checks: run `mise run gate` before every push (`hk.pkl` enforces this on `pre-push`).
- Canonical agent entrypoint: keep this single root `AGENTS.md`. Never add `CLAUDE.md`, `GEMINI.md`, `.cursorrules`, `.windsurfrules`, or `.clinerules`.
- Track future work in GitHub Issues, never in permanent planning files.
- Sync with `git pull --ff-only` before starting work, commit and push incrementally in small logical slices, and attach UI PR screenshots via `gh pr create --attach '<file>#<alt>'`.
- For Cloudflare projects, use `cf` CLI (`cf cli search`) instead of `wrangler`; keep DNS changes in `dnscontrol` GitOps.
- Delete merged local/remote branches, remove temporary worktrees, and fast-forward `main` after every PR merge.
- Discover installed skills dynamically before non-trivial work: prefer Matt Pocock's skills for engineering/architecture/review and Emil Kowalski's skills for design/UI/motion.

Task guides:
- [Domain docs](docs/agents/domain.md)
- [Issue tracker](docs/agents/issue-tracker.md)
- [Triage labels](docs/agents/triage-labels.md)
