# Engineering Standards

Repo-scaffolding, CI security, and multi-repo migration standards for `thedavidweng` repositories. Drifting repos are migrated, not grandfathered.

## Git, CLI, and Workspace Defaults

- **Git**: sync before work (`git pull --ff-only`); shallow-clone (`git clone --depth 1`); commit and push completed work incrementally in small Conventional-Commit slices without waiting to be asked. Never add agent co-author trailers or agent names to commits or branches. Check that a bot review comment is true before fixing it, and resolve every comment before merging. After PR merge, delete local/remote branches, remove temporary worktrees, and fast-forward `main`.
- **CLI & PRs**: attach UI PR/issue screenshots natively (`gh pr create --attach '<file>#<alt>'` / `gh pr comment <n> --attach` / `gh issue create --attach`); use `cf` CLI for Cloudflare (not `wrangler`) and `dnscontrol` GitOps for DNS.
- **Code, Docs & Hygiene**: code is source of truth; track future work in GitHub Issues (no permanent plan files); test real behavior and follow the [shared test rules](https://github.com/thedavidweng/.github/blob/main/AGENTS.md#tests-and-ci): a test must catch a product bug that no cheaper test catches. Keep a root `AGENTS.md`; path-specific rules go in a nested `AGENTS.md` that the root file points to (no `CLAUDE.md`, `GEMINI.md`, `.cursorrules`, `.windsurfrules`, `.clinerules`), and keep `..` free of stray files (use `.scratch/` or `/tmp/`).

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
- Run CI in [lanes](https://github.com/thedavidweng/.github#ci-lanes): a pull request runs the fast lane, a daily run on `main` runs everything and opens an issue when it fails, and a change to only docs or comments runs nothing. Use the lanes when CI takes more than about two minutes or uses more than one platform.
- Merge several ready pull requests with `scripts/merge-queue.sh <owner/repo> <pr>...`: it updates each branch, waits for its checks and merges, one at a time. GitHub's own merge queue needs an organization.
- Place private-repo CI by duration: jobs under about two minutes stay on GitHub-hosted runners; merge slower ones into one job on `instabox-medium`, whose free plan limits job starts per day.
- When GitHub starts no jobs because minutes or billing ran out, run the commands of every required job locally on the exact commit to be merged, and record each command and its result in the PR. When they all pass, merge past the unmet required checks with `gh pr merge --admin`. This covers only jobs that never started: a job that ran and failed still blocks, and so does any other unmet requirement.
- Give CI the narrowest token that works, scoped to one repo and one purpose; list the exact permissions when asking for one. Use an account-wide token only for one-off setup, never in CI. Remove tokens and workflows that a migration leaves unused.
- Pass `arbitre --profile default` and `zizmor`; configure weekly Dependabot with `cooldown: default-days: 7` and grouped `github-actions` minor/patch updates.
- Install project-level skills by reference (`npx skills add <pkg> -a codex` into `.agents/skills/` + gitignored `.claude/skills -> ../.agents/skills`); never copy upstream skill prose into repo docs.

## 3. Sweeping Multi-Repo Changes

Run cross-repo migrations and audits from `home`:

1. Identify target repos via `./scripts/audit-repos.sh --json ..` or [docs/repos.md](repos.md).
2. Shallow-clone missing targets (`git clone --depth 1`) to `../<repo>`; fast-forward clean existing targets (`git pull --ff-only`, never overwrite dirty trees).
3. Work on a dedicated branch (or isolated worktree for parallel agents) inside each target repo. Finish one pilot repo and confirm its CI is green before rolling the change out. Check open Dependabot PRs first; the fix may already exist.
4. Pass each target repo's own `mise run gate` and open one Conventional-Commit PR per repo.
5. After merge: delete local/remote branches, remove worktrees, and fast-forward `main`.
6. Return to `home` and re-run `./scripts/audit-repos.sh ..` to confirm drift decreased.

## 4. Apple Simulators

- **Minimal persistent fleet**: keep only a small persistent simulator roster per installed runtime (1–2 iPhones covering target form factors, at most 1 iPad if testing universal layouts, at most 1 Apple TV if using tvOS). Delete Xcode's unused default matrix, unavailable runtimes/devices (`xcrun simctl delete unavailable`), and stale PR/template devices (`simslim delete <udid>`).
- **Reuse by config, never spawn per run**: project test scripts and agents must target an existing persistent simulator via local git/env config (such as `git config <repo>.simulatorUDID <udid>`) and never commit hardcoded UDIDs or leave throwaway PR/test simulators behind; any temporary device created for a spike must be deleted in a cleanup `trap`.
- **Service slimming**: use `simslim` (`brew install mobai-app/tap/simslim`) to slim iOS, tvOS, watchOS, and visionOS Simulators; persistent overrides (including `--no-boot`) require iOS/tvOS 18.5+, watchOS 11.5+, or visionOS 2.5+.
- **Baseline persistence and disk hygiene**: run `simslim on <udid> --no-boot` on shutdown simulators (disables wallpaper, widgets, Live Activities, and ~170 other unused background daemons across reboots without booting); re-apply after simulator erase, recreate, or runtime upgrades (for example via a periodic `topgrade` command targeting shutdown simulators), and reclaim cache/log bloat on long-lived simulators with `simslim disk-plan <udid>` / `simslim disk-clean <udid> --categories caches,logs,temporary --confirm`.
- **Interactive vs deterministic runs**: for interactive iOS 18.5+ development and agent exploration, use `simslim auto <udid>` and `simslim auto report <udid>` (on tvOS/watchOS/visionOS, apply a committed JSON profile with `simslim on <udid> --profile <file>`). For deterministic serial test scripts and CI, commit a project-level JSON profile instead of `auto`, apply it before booting, and guard the booted simulator with `simslim verify` and `simslim doctor --requires ...`.
- **Parallel testing and global `watch`**: Xcode parallel-testing clones (`xcrun simctl clone`) start stock without inherited overrides, so use `simslim watch --profile <file>` scoped to the testing device set for parallel runs. Do not enable the global `simslim watch` service (`brew services start simslim`) without a shared `$(brew --prefix)/etc/simslim.json` covering every project's kept daemons, because `watch` re-disables daemons kept by project-specific `--profile` runs (and stock workflows).

## 5. Xcode Worktree Builds and Compilation Caching

- **Per-worktree DerivedData**: pass `-derivedDataPath` inside a gitignored directory within the current worktree (for example, `$WORKTREE_ROOT/.build/xcode` or `$WORKTREE_ROOT/<subdir>/build/DerivedData`) so parallel worktrees never collide on build databases, indexes, or products. Keep Debug and Release DerivedData separate when a repo builds both.
- **Global shared CAS cache**: a custom `-derivedDataPath` moves `COMPILATION_CACHE_CAS_PATH` inside that worktree by default. Pin compilation caching to one shared machine-wide CAS store outside `DerivedData`:
  - `COMPILATION_CACHE_ENABLE_CACHING=YES`
  - `COMPILATION_CACHE_CAS_PATH="${COMPILATION_CACHE_CAS_PATH:-$HOME/Library/Caches/Xcode/CompilationCache.noindex}"` (in `project.yml`/`.xcconfig`: `$(HOME)/Library/Caches/Xcode/CompilationCache.noindex`)
- **Prefix mapping (including worktree root)**: enable all four Xcode prefix-mapping toggles and map the canonical worktree root (plus `-derivedDataPath` if placed outside the worktree) so SwiftPM checkouts, generated module maps, and monorepo subprojects produce identical cache keys across worktrees:
  - `SWIFT_ENABLE_PREFIX_MAPPING=YES` and `SWIFT_ENABLE_PROJECT_PREFIX_MAPPING=YES`
  - `CLANG_ENABLE_PREFIX_MAPPING=YES` and `CLANG_ENABLE_PROJECT_PREFIX_MAPPING=YES`
  - `SWIFT_OTHER_PREFIX_MAPPINGS="$WORKTREE_ROOT=/^worktree"` and `CLANG_OTHER_PREFIX_MAPPINGS="$WORKTREE_ROOT=/^worktree"` (resolve `WORKTREE_ROOT` as a physical path via `pwd -P`; in `project.yml` when the Xcode project sits below the worktree root, normalize the relative parent via `:standardizepath`).
- **Propagate to SwiftPM targets**: project-level settings in `project.yml`/`.xcodeproj` (including base `.xcconfig` files) apply to project targets in Xcode IDE builds but do not propagate to SwiftPM package targets. Pass the cache and prefix-mapping settings on every `xcodebuild` invocation in build/test scripts (CLI overrides or `-xcconfig`) so package targets share the cache too.
- **Stable root SwiftPM package name**: when a repo links a root `Package.swift` as a local package, SwiftPM derives `-package-name` from the worktree directory basename, busting cross-worktree cache keys when worktree directories have different names. Pass `SWIFT_PACKAGE_NAME=<CanonicalPackageName>` on `xcodebuild` (and in `project.yml`); note this is a build-wide override that groups modules under one Swift `package` access scope, so use it only when that shared scope is intended.
- **Verification**: build two separate worktrees against the same `COMPILATION_CACHE_CAS_PATH` and check `CompilationCacheMetrics` on the second build (`~100%` of cacheable tasks). Add `COMPILATION_CACHE_ENABLE_DIAGNOSTIC_REMARKS=YES` only when diagnosing misses; keep it off by default.
