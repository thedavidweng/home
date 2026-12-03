# {{PROJECT_NAME}}

- Toolchain and checks: run `mise run gate` before every push (`hk.pkl` enforces this on `pre-push`).
- Canonical agent entrypoint: keep this single root `AGENTS.md`. Never add `CLAUDE.md`, `GEMINI.md`, `.cursorrules`, `.windsurfrules`, or `.clinerules`.
- Track future work in GitHub Issues, never in permanent planning files.
- Delete merged local/remote branches, remove temporary worktrees, and fast-forward `main` after every PR merge.

Task guides:
- [Domain docs](docs/agents/domain.md)
- [Issue tracker](docs/agents/issue-tracker.md)
- [Triage labels](docs/agents/triage-labels.md)
