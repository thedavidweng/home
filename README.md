# home

Personal Engineering OS for `thedavidweng` repositories: non-negotiable development standards, shared configs, starter templates, and compliance scripts.

This repository is public and portable. It stores zero machine paths, personal emails, or secrets.

## Ecosystem Index

| Repository | Visibility | Role |
| --- | --- | --- |
| [home](https://github.com/thedavidweng/home) | Public | Engineering standards, starter templates, shared configs, repo audit scripts |
| [.github](https://github.com/thedavidweng/.github) | Public | Reusable GitHub Actions workflows (`dependabot-automerge`, `release-please`, `workflow-lint`) |
| [skills](https://github.com/thedavidweng/skills) | Public | Reusable agent `SKILL.md` workflows |
| [homebrew-tap](https://github.com/thedavidweng/homebrew-tap) | Public | Homebrew software distribution |
| [dotfiles](https://github.com/thedavidweng/dotfiles) | Private | Machine bootstrap via `chezmoi` (`Brewfile`, global `mise`, shell, git config) |
| [infra](https://github.com/thedavidweng/infra) | Private | Server Docker Compose stacks and GitOps deployments |
| `~/.agents/AGENTS.md` | Local only | Per-machine agent instructions and local directory rules |

## Quickstart

Run agents from `home` to inspect or change sibling repositories under `../<repo>` (see [docs/repos.md](docs/repos.md)).

Scaffold a new project in the parent workspace:

```sh
./scripts/new-project.sh go-cli my-tool
./scripts/new-project.sh typescript my-app
```

Audit local repositories for convention drift (tool versions are compared with the pins in `home`):

```sh
./scripts/audit-repos.sh ..
```

Run all local quality gates on `home`:

```sh
mise run gate
```

After changing `templates/` or `configs/`, generate a project from each template and run its gate:

```sh
mise run test-templates
```

## Layout

- [AGENTS.md](AGENTS.md): Canonical coding agent rules
- [CONTRIBUTING.md](CONTRIBUTING.md): Branch, PR, release, and naming workflow
- [GLOSSARY.md](GLOSSARY.md): Domain vocabulary
- [docs/standards.md](docs/standards.md): Full engineering contract
- [docs/design.md](docs/design.md): Interface design standards
- [docs/repos.md](docs/repos.md): Active repository catalog (public and private)
- [docs/developer-profile.md](docs/developer-profile.md): Developer profile and anti-patterns
- [docs/adr/](docs/adr/): Architecture Decision Records
- [configs/](configs/): Shared config sources copied into new projects
- [templates/](templates/): Starter templates (`common`, `go-cli`, `typescript`)
- [scripts/](scripts/): Project scaffolding, convention checks, and repo audit
- [tools/README.md](tools/README.md): Developer tooling policy
