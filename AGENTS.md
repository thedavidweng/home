# Personal Engineering OS

Canonical index for `home` and `thedavidweng` repositories. Load only the file the task needs. If your global rules do not already cover git, CLI and workspace defaults, read [docs/standards.md](docs/standards.md) first.

## Always-On Invariants

- **Gate**: run `mise run gate` before every push.
- **Deployment, hardware & ops**: consult `../infra` and its `AGENTS.md` first; never reinvent or bypass its stacks, playbooks, or runbooks from another repo.
- **Work**: code is the source of truth. Track future work in GitHub Issues, never in permanent plan files. Test real behavior without padding coverage. Commit and push without waiting to be asked.
- **UI copy** (toasts, hints, labels, dialogs): say what happened and what to do next, nothing more. Never justify the design ("so the singer isn't cut off"); that belongs in comments, commits, or ADRs. Example: `"ALL THE LOVE" added to Up Next. To switch now, right-click and choose Play Now.`
- **Public record**: every Public repo in [docs/repos.md](docs/repos.md), `home` included, carries only generic, tool-level content with relative paths and placeholders, in code, commits, PRs, issues, comments, docs, fixtures, and logs. Personal context (machine and host names, absolute or home-directory paths, local usernames, emails, IPs, account or node IDs, personal data such as library contents and sizes, personal plans and decisions) goes to private `../infra` issues; secrets go only to `bws` ([environment](docs/agents/environment.md)). The handle `thedavidweng` is fine. Scrub before writing anything public.

## Launchpad

Run agents from `home`, but never clone or create project repositories inside it; `.scratch/` holds temporary artifacts, deleted when the task ends. Own repos live at `../<repo>` (missing: `git clone --depth 1 git@github.com:thedavidweng/<repo>.git ../<repo>`), third-party repos and forks at `../fork/<repo>`.

## Index

| Need | Read |
| --- | --- |
| Repository catalog | [docs/repos.md](docs/repos.md) |
| Engineering, git, CI security, multi-repo changes | [docs/standards.md](docs/standards.md) |
| Branch, PR, post-merge workflow | [CONTRIBUTING.md](CONTRIBUTING.md) |
| Stack defaults, skill sources, anti-patterns | [docs/developer-profile.md](docs/developer-profile.md) |
| Glossary and ADRs | [docs/agents/domain.md](docs/agents/domain.md) |
| Issues, attachments, [triage labels](docs/agents/triage-labels.md) | [docs/agents/issue-tracker.md](docs/agents/issue-tracker.md) |
| Tailnet devices and `bws` secrets | [docs/agents/environment.md](docs/agents/environment.md) |
