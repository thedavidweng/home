# Personal Engineering Standards

Canonical agent instructions for `home` and every `thedavidweng` repository.

- Run `mise run gate` before every push (`hk.pkl` enforces this on `pre-push`).
- Keep one root `AGENTS.md` per repository. Do not create `CLAUDE.md`, `GEMINI.md`, `.cursorrules`, `.windsurfrules`, or `.clinerules`.
- Keep this repository public and machine-agnostic: use relative paths only and never store personal directories, emails, tokens, or private host details.
- Task-specific references:
  - [Full engineering standards](docs/standards.md)
  - [Developer profile and anti-patterns](docs/developer-profile.md)
  - [Domain docs](docs/agents/domain.md)
  - [Issue tracker and Wayfinding](docs/agents/issue-tracker.md)
  - [Triage labels](docs/agents/triage-labels.md)

## Core Principles

Ask in order and stop at the first "yes":

1. Does this need to exist?
2. Can the standard library, first-party platform API, or an installed dependency solve it?
3. Otherwise, write the smallest working implementation.

- No fallback code, defensive wrappers, speculative abstractions, dead code, or placeholder implementations.
- Separate domain logic from UI and framework layers where practical.
- Never silently degrade or swallow failures at trust boundaries or data-write paths.

## Git and Post-Merge Cleanup

- Sync before starting work: `git pull --ff-only` on `main`, and sync/rebase active feature branches before writing code.
- Clone with `git clone --depth 1 <url>` by default; run `git fetch --unshallow` (or `--deepen=<n>`) only when commit history is needed.
- Commit and push incrementally in small, self-contained logical slices as work progresses.
- Use Conventional Commits and Semantic Versioning.
- Do work on dedicated branches (`feat/`, `fix/`, etc.) and deliver through pull requests.
- Attach UI or visual proof natively with `gh pr create --attach '<file>#<alt>'` (or `gh pr comment <n> --attach '<file>#<alt>'`).
- Commit with the user's configured Git identity. Never add an agent as author or co-author, and never put agent names in branch names or commits.
- After merging a PR:
  1. Delete the merged local branch and remote branch.
  2. Remove temporary worktrees (`git worktree remove` / `git worktree prune`).
  3. Fast-forward `main` to `origin/main`.

## Tooling and Workspace

- Use Cloudflare's `cf` CLI instead of `wrangler` (`cf cli search "<task>"` to discover commands, `cf migrate` for legacy Wrangler configs). Keep Cloudflare DNS changes in `dnscontrol` GitOps only; never mutate DNS manually via web, API, or `cf`.
- Keep own repositories directly under `<workspace>/<kebab-case-repo>`. Place all third-party repositories and forks under `<workspace>/fork/` (never loose in workspace root or ad-hoc subdirectories). Keep workspace root free of stray logs, temp files, duplicate clones, and archived repos.

## Documentation and Domain Model

- Implementation code is the authority for runtime behavior.
- Store domain terms in root `GLOSSARY.md` (or `GLOSSARY-MAP.md` for multi-context repos), created lazily. Zero implementation details in the glossary.
- Record durable trade-off decisions in `docs/adr/NNNN-slug.md` only when hard to reverse, surprising without context, and a genuine trade-off.
- Organize human docs with Diátaxis (Tutorials, How-to guides, Reference, Explanation).
- Track future work in GitHub Issues, never in permanent planning `.md` files. Remove stale or superseded docs.
- `CHANGELOG.md` is owned by `release-please`. Never edit it by hand.
- Write technical prose in concise, active-voice English (ASD-STE100 spirit). Deliverables describe final state only, without draft or review-round chatter.

## Quality and Security Gates

- Every repo uses `mise.toml` with a `gate` task and `hk.pkl` running `mise run gate` on `pre-push`.
- Keep non-test comments under 5% of non-blank lines (excluding `//go:`, `//nolint`, and shebangs). Explain *why*, never *what*.
- Pin every GitHub Action `uses:` to a full 40-character commit SHA with `# vX.Y.Z`.
- Set top-level `permissions: {}` (or read-only), `persist-credentials: false`, `timeout-minutes`, and `concurrency` in workflows.
- Lint workflows with `jactionlint --profile default` and `zizmor`.
- Configure weekly Dependabot updates with `cooldown: default-days: 7` and grouped `github-actions` minor/patch updates.
- Test real product behavior and critical contracts. Never generate defensive or coverage-gaming tests. Verify real user flows and report verification scope honestly.

## Naming

- Use `kebab-case` for repository names, CLI binaries, and doc filenames. Do not grandfather drifting names; plan compatibility-safe migrations.

## Taste and Skill Routing

- **Dynamic discovery**: Before non-trivial work, inspect the currently installed skills for the domain rather than relying on a static list. Installed skill sets expand and update upstream.
- **Engineering and architecture** (domain modeling, specs, grilling, TDD, refactoring, code review, PRs, repo conventions): prefer **Matt Pocock's** installed skill set.
- **Design, UI, and motion** (interface polish, micro-interactions, animations, choreography, gestures, responsive/mobile-native feel, UI stress-testing): prefer **Emil Kowalski's** installed skill set.
- **Personal and maintenance workflows**: prefer `thedavidweng/skills` when applicable.
- **Taste baseline**:
  - *Engineering*: deep modules, explicit domain vocabulary, minimal high-signal tests, zero slop or fluff.
  - *Design*: native platform feel, readable sans-serif typography, tactile interruptible motion, optical alignment, IME-safe and accessible controls, zero generic AI templates.
