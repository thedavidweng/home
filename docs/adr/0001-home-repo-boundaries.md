# ADR-0001: Home Repository Boundaries

## Status

Accepted

## Context

Global dotfiles (`chezmoi`), shared GitHub Actions (`.github`), reusable agent workflows (`skills`), Homebrew taps (`homebrew-tap`), and server deployments (`infra`) already live in dedicated repositories. Machine-local rules also live in `~/.agents/AGENTS.md` because they reference private local paths and domain notes. Mixing private machine state into a public engineering standards repo leaks personal environment details and couples projects to one workstation.

## Decision

Keep `home` as a public, machine-agnostic Personal Engineering OS repository containing only:

- Universal engineering standards and ADR/domain conventions.
- Shared project config baselines (`configs/`) and self-contained starter templates (`templates/`).
- Portable repository scaffolding, convention-checking, and drift-auditing scripts (`scripts/`).
- An ecosystem index linking to public (`.github`, `skills`, `homebrew-tap`) and private (`dotfiles`, `infra`) repositories.

All paths inside `home` remain relative. New projects copy configs and templates so every product repository works standalone without symlinks back to `home`.

## Consequences

- `home` can remain public and CI-verified without exposing workstation paths, emails, or secrets.
- Changes in `home/configs/` do not silently mutate existing repositories; `scripts/audit-repos.sh` surfaces drift so repositories can be updated explicitly.
- Workstation setup (`Brewfile`, shell, git signing, private `chezmoi` templates) stays in the private `dotfiles` repository.
