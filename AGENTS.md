# Personal Engineering OS

Canonical index for `home` and `thedavidweng` repositories. Load only the referenced file needed for the current task.

## Always-On Invariants

- Run `mise run gate` before every push (`hk.pkl` enforces this on `pre-push`).
- Keep one root `AGENTS.md`. Never create `CLAUDE.md`, `GEMINI.md`, `.cursorrules`, `.windsurfrules`, or `.clinerules`.
- Keep `home` public and portable: relative paths only, zero machine paths, emails, or secrets.

## Index

| Need | Read |
| --- | --- |
| Engineering, git, CLI, security, and hygiene rules | [docs/standards.md](docs/standards.md) |
| Branch, PR, `gh --attach`, and post-merge workflow | [CONTRIBUTING.md](CONTRIBUTING.md) |
| Stack defaults, skill routing, and anti-patterns | [docs/developer-profile.md](docs/developer-profile.md) |
| Domain vocabulary (`GLOSSARY.md`) and ADRs (`docs/adr/`) | [docs/agents/domain.md](docs/agents/domain.md) |
| Issue tracker (`gh`) and attachments | [docs/agents/issue-tracker.md](docs/agents/issue-tracker.md) |
| Issue triage label mapping | [docs/agents/triage-labels.md](docs/agents/triage-labels.md) |

## Skill Routing (Reference Only)

Discover installed skills dynamically at runtime; never copy upstream skill prose into repo docs.

- **Engineering, architecture, specs, testing, review**: `mattpocock/skills`
- **Design, UI polish, micro-interactions, motion, gestures**: `emilkowalski/skills`
- **Maintenance, CI slimming, personal workflows**: `thedavidweng/skills`
- **Project-level install**: `npx skills add <owner/repo> -a codex`, plus gitignored symlink `.claude/skills -> ../.agents/skills`.
