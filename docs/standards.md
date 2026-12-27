# Engineering Standards

Repo-scaffolding, CI security, and multi-repo migration standards for `thedavidweng` repositories. Drifting repos are migrated, not grandfathered.

## Git, CLI, and Workspace Defaults

- **Git**: sync before work (`git pull --ff-only`); shallow-clone (`git clone --depth 1`); commit and push completed work incrementally in small Conventional-Commit slices without waiting to be asked. Never add agent co-author trailers or agent names to commits or branches. After PR merge, delete local/remote branches, remove temporary worktrees, and fast-forward `main`.
- **CLI & PRs**: attach UI PR/issue screenshots natively (`gh pr create --attach '<file>#<alt>'` / `gh pr comment <n> --attach` / `gh issue create --attach`); use `cf` CLI for Cloudflare (not `wrangler`) and `dnscontrol` GitOps for DNS.
- **Code, Docs & Hygiene**: code is source of truth; track future work in GitHub Issues (no permanent plan files); test real behavior without padding coverage. Keep a root `AGENTS.md`; path-specific rules go in a nested `AGENTS.md` that the root file points to (no `CLAUDE.md`, `GEMINI.md`, `.cursorrules`, `.windsurfrules`, `.clinerules`), and keep `..` free of stray files (use `.scratch/` or `/tmp/`).

## 1. Layout and Naming

- Agent entrypoint drift is checked by [the convention gate](../scripts/check-agent-entrypoint.sh).
- Always-loaded agent context only shrinks: `mise run gate` enforces the byte limits in each repo (`context-budget.txt` in `home`). Lower a limit after trimming; never raise it.
- Domain vocabulary in root `GLOSSARY.md` (or `GLOSSARY-MAP.md`), ADRs in `docs/adr/NNNN-slug.md`, agent adapters in `docs/agents/`.
- Gitignore `.scratch/` for spikes and temporary research.
- Use ecosystem-native source layouts (`cmd/`+`internal/`, `src/`+`tests/`, `Sources/`+`Tests/`).
- Use `kebab-case` for repos, CLIs, and doc filenames (keep standard root files like `AGENTS.md`, `GLOSSARY.md`, `README.md`, `CONTRIBUTING.md`).
- `CHANGELOG.md` is owned by `release-please`; organize human docs with Diátaxis; write concise, active-voice technical English (ASD-STE100 spirit) and deliver final-state artifacts only.

## 2. Quality Gates and Supply-Chain Security

- Every repo defines `mise.toml` (`[tasks.gate]`) and `hk.pkl` (`pre-push` runs `mise run gate`).
- Keep non-test comments under 5% of non-blank lines (excluding `//go:`, `//nolint`, `#!`); explain *why*, never *what*.
- Reuse `thedavidweng/.github` workflows; pin every `uses:` to a 40-char commit SHA (`# vX.Y.Z`).
- Set top-level `permissions: {}` (or read-only), `persist-credentials: false`, `timeout-minutes`, and `concurrency`.
- Pass `arbitre --profile default` and `zizmor`; configure weekly Dependabot with `cooldown: default-days: 7` and grouped `github-actions` minor/patch updates.
- Install project-level skills by reference (`npx skills add <pkg> -a codex` into `.agents/skills/` + gitignored `.claude/skills -> ../.agents/skills`); never copy upstream skill prose into repo docs.

## 3. Sweeping Multi-Repo Changes

Run cross-repo migrations and audits from `home`:

1. Identify target repos via `./scripts/audit-repos.sh --json ..` or [docs/repos.md](repos.md).
2. Shallow-clone missing targets (`git clone --depth 1`) to `../<repo>`; fast-forward clean existing targets (`git pull --ff-only`, never overwrite dirty trees).
3. Work on a dedicated branch (or isolated worktree for parallel agents) inside each target repo.
4. Pass each target repo's own `mise run gate` and open one Conventional-Commit PR per repo.
5. After merge: delete local/remote branches, remove worktrees, and fast-forward `main`.
6. Return to `home` and re-run `./scripts/audit-repos.sh ..` to confirm drift decreased.
