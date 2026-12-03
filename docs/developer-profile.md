# Developer Profile

Design-driven, Agent-first, Standards-oriented, Minimalist Software Engineering.

## Core Tendencies

- **Occam's Razor First**: Need check -> stdlib or platform API -> mature upstream -> smallest working code.
- **Single Source of Truth**: One authoritative tool and config per concern.
- **Latest Compatible Stable**: Adopt modern tools (`mise`, `hk`, `bun`, `uv`, `oxc` via `vite-plus`, `jactionlint`, `zizmor`) once verified.
- **Production Readiness**: Real-device/real-flow verification over "it compiles" or mocked dry runs.
- **Low Maintenance**: Automations must pay for themselves; delete low-value tests and stale docs.

## Technology Preferences

| Domain | Primary Stack | Notes |
| --- | --- | --- |
| CLI and API tools | Go + Cobra | Single binary, `--json` / `--read-only` / `--dry-run` / `--confirm`, Homebrew distribution |
| Web, SaaS, Frontend | TypeScript + Bun + Vite+ (`vp`) | Type-aware lint and format; keep Node compatibility where required |
| Apple native apps | Swift + SwiftUI + Apple frameworks | Minimize third-party packages |
| Automation and data | Python + `uv` | Reproducible scripts, no manual virtualenv management |
| Systems and hardware | Rust or C/C++ | Respect target SDK/ABI and compile-time/binary-size budgets |
| Cloudflare | `cf` CLI + `dnscontrol` | `cf` over `wrangler` (`cf cli search`, `cf migrate`); DNS via `dnscontrol` GitOps |
| Toolchain and hooks | `mise` + `hk` | Global `mise` + per-repo `mise.toml` and `hk.pkl` |

## Promoted Agent Reminders

Recurring corrections from coding-agent sessions now locked into repository rules:

1. **Post-merge cleanup**: Delete merged local/remote branches, remove temporary worktrees, fast-forward `main`.
2. **Single `AGENTS.md`**: Never duplicate into `CLAUDE.md`, `GEMINI.md`, `.cursorrules`, `.windsurfrules`, or `.clinerules`.
3. **Domain & ADR discipline**: `GLOSSARY.md` at root (or `GLOSSARY-MAP.md`), `docs/adr/NNNN-slug.md` only for hard-to-reverse trade-offs, no implementation details in glossaries.
4. **Diátaxis + GitHub Issues**: Tutorials / How-to / Reference / Explanation for docs; track future work in Issues, not permanent planning `.md` files.
5. **ASD-STE100 + Final-State Deliverables**: Short active-voice sentences; omit draft/review chatter.
6. **Workflow hygiene**: Pin all GitHub Actions to 40-char SHAs (`# vX.Y.Z`), lint with `jactionlint` + `zizmor`, keep Dependabot 7-day cooldown.
7. **Agent identity hygiene**: Commit with user's Git identity; never add agent co-author trailers or agent names in branches.
8. **`cf` CLI over `wrangler`**: Use `cf cli search "<task>"` and `cf migrate`; keep DNS changes in `dnscontrol`.
9. **Visual proof with `gh --attach`**: Use `gh pr create --attach '<file>#<alt>'` / `gh pr comment --attach` / `gh issue create --attach` for screenshots and videos.
10. **Pre-dev sync & incremental push**: Run `git pull --ff-only` before starting work; commit and push small logical slices while building.
11. **Shallow clone & `fork/` hygiene**: Default to `git clone --depth 1`; keep all third-party repos and forks strictly under `<workspace>/fork/`.

## Anti-Patterns to Reject

| Anti-Pattern | Failure Mode | Required Rule |
| --- | --- | --- |
| Reinventing the wheel | Custom parser/wrapper when mature upstream exists | Research official SDK and upstream first |
| Toolchain duplication | Mixing `bun` + `pnpm`, or `lefthook` + `hk` | One authoritative tool per repo concern |
| AI slop | Defensive fallbacks, dead code, empty abstractions | Delete dead paths; validate only at boundaries |
| Defensive testing | Mirroring constants or testing getters to pad coverage | Test real contracts, security boundaries, and flows |
| Documentation bloat | Accumulating stale specs, plans, and duplicate rules | Single source of truth; delete superseded docs |
| Configuration drift | Legacy repos skipping `mise`, `hk`, or SHA pinning | Detect with `scripts/audit-repos.sh` and migrate |

## Taste and Craft

- **Engineering Taste** (Matt Pocock spirit): deep modules with narrow interfaces, explicit domain terms in `GLOSSARY.md`, minimal high-signal tests, direct concise prose with zero fluff.
- **Design and UI Taste** (Emil Kowalski spirit): native platform feel, purposeful interruptible motion (never sluggish keyboard animations or decorative bloat), readable sans-serif typography (avoid display serifs and generic AI templates), plain user-facing copy, IME-safe inputs, discoverable primary controls, and real-device verification across mobile and desktop.

## Living Skill Routing

Route work by domain and preferred source rather than hardcoding static skill rosters, so upstream skill additions and updates take effect automatically:

| Domain | Preferred Skill Source | Discovery Rule |
| --- | --- | --- |
| Software engineering, architecture, testing, review | Matt Pocock (`mattpocock/skills`) | Inspect currently installed engineering skills; do not hardcode a static list |
| UI design, interaction polish, motion, gestures | Emil Kowalski's design-engineering skills | Inspect currently installed design/motion skills; do not hardcode a static list |
| Repo maintenance, CI slimming, release ops | `thedavidweng/skills` | Inspect installed maintenance skills first |
| *(Extensible)* Future domains | Add row by domain + source | Keep routing principle-based as new skill packs are installed |
