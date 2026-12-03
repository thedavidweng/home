# Glossary

Canonical domain terms for `home`. Keep implementation details out of this file.

**Engineering OS**
The repository set that coordinates development standards, shared CI workflows, reusable agent skills, machine dotfiles, and infrastructure across independent product repositories.
_Avoid_: Monorepo, Global Dotfiles

**Quality Gate**
The single local command (`mise run gate`) and CI check that verifies formatting, linting, workflow security, convention budgets, and tests before code lands on `main`.
_Avoid_: Check Script, Pre-flight

**Starter Template**
A minimal, self-contained project skeleton copied into a new repository so the project runs independently without symlinks back to `home`.
_Avoid_: Boilerplate, Scaffold Pack

**Convention Drift**
Any divergence between a repository's tracked configuration or naming and the rules defined in `docs/standards.md`.
_Avoid_: Legacy Exception, Grandfathered State

**Triage Role**
One of the five issue lifecycle states (`needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`) used by humans and agents to route work.
_Avoid_: Ticket Status, Priority Tag

**Canonical Agent Entrypoint**
The single root `AGENTS.md` file in a repository that holds hard project rules and links to `docs/agents/` references.
_Avoid_: Tool Instructions, Prompt File
