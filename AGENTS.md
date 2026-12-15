# Personal Engineering OS

Canonical index for `home` and `thedavidweng` repositories. Load only the referenced file needed for the current task.

## Always-On Invariants

- **Git**: sync before work (`git pull --ff-only`); shallow-clone (`git clone --depth 1`); commit and push completed work incrementally in small Conventional-Commit slices without waiting to be asked. Never add agent co-author trailers or agent names to commits or branches. After PR merge, delete local/remote branches, remove temporary worktrees, and fast-forward `main`.
- **Gate**: run `mise run gate` before every push (`hk.pkl` enforces this on `pre-push`).
- **Deployment, hardware & ops**: for any task involving deployment, hardware, or operations, consult `../infra` and its `AGENTS.md` first; do not reinvent or bypass its stacks, playbooks, or runbooks from `home` or another repo.
- **CLI & PRs**: attach UI PR/issue screenshots natively (`gh pr create --attach '<file>#<alt>'` / `gh pr comment <n> --attach` / `gh issue create --attach`); use `cf` CLI for Cloudflare (not `wrangler`) and `dnscontrol` GitOps for DNS.
- **Code, Docs & Hygiene**: code is source of truth; track future work in GitHub Issues (no permanent plan files); test real behavior without padding coverage. Keep one root `AGENTS.md` (no `CLAUDE.md`, `GEMINI.md`, `.cursorrules`, `.windsurfrules`, `.clinerules`), and keep `..` free of stray files (use `.scratch/` or `/tmp/`).
- **UI copy**: toasts, hints, labels, and dialogs say what happened and what to do next, nothing more. Do not explain or justify the design behind a behavior ("so the singer isn't cut off"); that reasoning belongs in code comments, commits, or ADRs. Example: `"ALL THE LOVE" added to Up Next. To switch now, right-click and choose Play Now.`
- **Public record**: every Public repo in [docs/repos.md](docs/repos.md), `home` included, is a public record. Its code, commits, PRs, issues, comments, docs, fixtures, and logs carry only generic, tool-level content with relative paths and placeholders. Personal context (machine and host names, absolute or home-directory paths, local usernames, emails, IPs, account or node IDs, personal data such as library contents and sizes, personal plans and decisions) goes to private `../infra` issues; secrets go only to `bws` ([environment](docs/agents/environment.md)). The public GitHub handle `thedavidweng` is fine. Scrub before writing anything public.

## Multi-Repo Launchpad

Run agents from `home`. `home` is a launchpad, not a workspace for project repositories: never clone or create project repositories inside `home/`; use `.scratch/` only for temporary non-repository artifacts and delete them when the task ends. Sibling own repos live at `../<repo>`; third-party repos and forks live at `../fork/<repo>`.

- If an own repo is missing locally: `git clone --depth 1 git@github.com/thedavidweng/<repo>.git ../<repo>`
- Core OS pointers: `../.github` (shared workflows), `../skills` (agent skills), `../dotfiles` (private machine config), `../infra` (private servers), `../dnscontrol` (private DNS), `../memory-wiki` (private wiki), `../homebrew-tap` (packages).
- Full active catalog (public + private) and sweeping multi-repo change rules: [docs/repos.md](docs/repos.md) and [docs/standards.md](docs/standards.md).

## Index

| Need | Read |
| --- | --- |
| Full active repository catalog (public + private) | [docs/repos.md](docs/repos.md) |
| Engineering, git, CLI, security, hygiene, and sweeping-change rules | [docs/standards.md](docs/standards.md) |
| Branch, PR, `gh --attach`, and post-merge workflow | [CONTRIBUTING.md](CONTRIBUTING.md) |
| Stack defaults, skill routing, and anti-patterns | [docs/developer-profile.md](docs/developer-profile.md) |
| Domain vocabulary (`GLOSSARY.md`) and ADRs (`docs/adr/`) | [docs/agents/domain.md](docs/agents/domain.md) |
| Issue tracker (`gh`) and attachments | [docs/agents/issue-tracker.md](docs/agents/issue-tracker.md) |
| Issue triage label mapping | [docs/agents/triage-labels.md](docs/agents/triage-labels.md) |
| Tailnet device discovery and secrets (`bws`) access | [docs/agents/environment.md](docs/agents/environment.md) |

## Skill Routing (Reference Only)

Discover installed skills dynamically at runtime; never copy upstream skill prose into repo docs.

- **Engineering, architecture, specs, testing, review**: `mattpocock/skills`
- **Design, UI polish, micro-interactions, motion, gestures**: `emilkowalski/skills`
- **Maintenance, CI slimming, personal workflows**: `thedavidweng/skills`
- **Project-level install**: `npx skills add <owner/repo> -a codex`, plus gitignored symlink `.claude/skills -> ../.agents/skills`.
