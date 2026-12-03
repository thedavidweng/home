# Engineering Standards

Concrete rules for all `thedavidweng` repositories. Drifting repos are migrated, not grandfathered.

## 1. Layout and Naming

- Single root `AGENTS.md`; forbid `CLAUDE.md`, `GEMINI.md`, `.cursorrules`, `.windsurfrules`, and `.clinerules`.
- Domain vocabulary in root `GLOSSARY.md` (or `GLOSSARY-MAP.md`), ADRs in `docs/adr/NNNN-slug.md`, agent adapters in `docs/agents/`.
- Gitignore `.scratch/` for spikes and temporary research.
- Use ecosystem-native source layouts (`cmd/`+`internal/`, `src/`+`tests/`, `Sources/`+`Tests/`).
- Use `kebab-case` for repos, CLIs, and doc filenames (keep standard root files like `AGENTS.md`, `GLOSSARY.md`, `README.md`, `CONTRIBUTING.md`).

## 2. Documentation

- Code is the source of truth for runtime behavior; `CHANGELOG.md` is owned by `release-please`.
- Organize human docs with Diátaxis; track future work in GitHub Issues (`docs/agents/triage-labels.md`), never permanent planning files.
- Write concise, active-voice technical English (ASD-STE100 spirit); deliver final-state artifacts only.

## 3. Git and Modern CLI Defaults

- Sync before work (`git pull --ff-only`); clone with `git clone --depth 1 <url>` by default.
- Commit and push incrementally in small logical slices using Conventional Commits and Semantic Versioning.
- Never add agent co-author trailers or agent names to commits or branches.
- Attach UI PR/issue screenshots natively via `gh pr create --attach '<file>#<alt>'` / `gh pr comment <n> --attach` / `gh issue create --attach`.
- Use Cloudflare's `cf` CLI (`cf cli search "<task>"`, `cf migrate`) instead of `wrangler`; keep DNS in `dnscontrol` GitOps.
- After PR merge: delete local and remote feature branches, remove temporary worktrees, fast-forward `main`.

## 4. Workspace Hygiene

- Keep own repos at `<workspace>/<kebab-case-repo>`; place all third-party repos and forks strictly under `<workspace>/fork/`.
- Keep workspace root free of stray logs, temp files, duplicate remotes, and cached archived repos.

## 5. Quality Gates and Supply-Chain Security

- Every repo defines `mise.toml` (`[tasks.gate]`) and `hk.pkl` (`pre-push` runs `mise run gate`).
- Keep non-test comments under 5% of non-blank lines (excluding `//go:`, `//nolint`, `#!`); explain *why*, never *what*.
- Reuse `thedavidweng/.github` workflows; pin every `uses:` to a 40-char commit SHA (`# vX.Y.Z`).
- Set top-level `permissions: {}` (or read-only), `persist-credentials: false`, `timeout-minutes`, and `concurrency`.
- Pass `jactionlint --profile default` and `zizmor`; configure weekly Dependabot with `cooldown: default-days: 7` and grouped `github-actions` minor/patch updates.

## 6. Testing and Skill References

- Test real behavior, security boundaries, and public contracts; never pad coverage or fabricate verification claims.
- Install project-level skills by reference (`npx skills add <pkg> -a codex` into `.agents/skills/` + gitignored `.claude/skills -> ../.agents/skills`); never copy upstream skill prose into repo docs.

## 7. Sweeping Multi-Repo Changes

Run cross-repo migrations and audits from `home`:

1. Identify target repos via `./scripts/audit-repos.sh --json ..` or [docs/repos.md](repos.md).
2. Shallow-clone missing targets (`git clone --depth 1`) to `../<repo>`; fast-forward clean existing targets (`git pull --ff-only`, never overwrite dirty trees).
3. Work on a dedicated branch (or isolated worktree for parallel agents) inside each target repo.
4. Pass each target repo's own `mise run gate` and open one Conventional-Commit PR per repo.
5. After merge: delete local/remote branches, remove worktrees, and fast-forward `main`.
6. Return to `home` and re-run `./scripts/audit-repos.sh ..` to confirm drift decreased.
