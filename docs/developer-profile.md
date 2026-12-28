# Developer Profile

Design-driven, agent-first, standards-oriented, minimalist software engineering.

## Stack Preferences

| Domain | Primary Stack | Notes |
| --- | --- | --- |
| CLI and API tools | Go + Cobra | Single binary, `--json` / `--read-only` / `--dry-run` / `--confirm`, Homebrew |
| Web, SaaS, Frontend | TypeScript + Bun (`bun lint`, `bun fmt`, `bun check`, `bun test`) + Vite | Type-aware lint; Vitest only where tests need Vite transforms; keep required Node compatibility |
| Apple native apps | Swift + SwiftUI + Apple frameworks | Minimize third-party packages; use `simslim` for Apple Simulator RAM management; per-worktree DerivedData + shared Xcode CAS cache with prefix mapping |
| Automation and data | Python + `uv` | Reproducible scripts, no manual virtualenv |
| Systems and hardware | Rust or C/C++ | Respect target SDK/ABI and binary/compile budgets |
| Cloudflare | `cf` CLI + `dnscontrol` | `cf` over `wrangler`; DNS via `dnscontrol` GitOps |
| Toolchain and hooks | `mise` + `hk` | Global `mise` + per-repo `mise.toml` and `hk.pkl` |
| Local containers (macOS) | OrbStack + Docker CLI | Default macOS container runtime (`orb`/`orbctl` CLI, dynamic RAM reclamation, Rosetta 2 `amd64`); do not run Colima alongside |

## Living Skill Routing

Route dynamically by domain and source; never hardcode static skill rosters.

| Domain | Source | Project Install |
| --- | --- | --- |
| Engineering, architecture, testing, review | `mattpocock/skills` | `npx skills add mattpocock/skills -a codex` |
| Design, UI polish, motion, gestures | `emilkowalski/skills` | `npx skills add emilkowalski/skills -a codex` |
| Maintenance, CI slimming, release ops | `thedavidweng/skills` | `npx skills add thedavidweng/skills -a codex` |
| *(Extensible)* Future domains | Add domain -> source row | Keep routing reference-only |

Discover installed skills dynamically at runtime; never copy upstream skill prose into repo docs.

- **Engineering, architecture, specs, testing, review**: `mattpocock/skills`
- **Design, UI polish, micro-interactions, motion, gestures**: `emilkowalski/skills`
- **Maintenance, CI slimming, personal workflows**: `thedavidweng/skills`
- **Project-level install**: `npx skills add <owner/repo> -a codex`, plus gitignored symlink `.claude/skills -> ../.agents/skills`.

## Anti-Patterns

| Anti-Pattern | Failure Mode | Required Rule |
| --- | --- | --- |
| Reinventing the wheel | Custom code where mature upstream exists | Check official SDK and upstream first |
| Toolchain duplication | Mixing `bun` + `pnpm`, `lefthook` + `hk`, or OrbStack + Colima | One authoritative tool per concern |
| AI slop | Defensive fallbacks, dead code, empty wrappers | Delete dead paths; validate at boundaries |
| Defensive testing | Mirroring constants or testing getters | Test real contracts and critical flows |
| Documentation bloat | Accumulating stale plans and copied rules | Single source of truth; progressive disclosure |
| Configuration drift | Legacy repos skipping `mise`, `hk`, or SHA pins | Audit with `scripts/audit-repos.sh` and migrate |
