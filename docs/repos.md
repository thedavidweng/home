# Repository Catalog

Active `thedavidweng` repositories (public and private). All paths are relative to `home`.

## Clone and Path Convention

- **Own repositories**: `../<repo>` (if absent: `git clone --depth 1 git@github.com:thedavidweng/<repo>.git ../<repo>`)
- **Third-party repos and forks**: `../fork/<repo>` (`git clone --depth 1 <url> ../fork/<repo>`)
- **No nested project repositories**: never clone or create project repositories inside `home/`; use `.scratch/` only for temporary non-repository artifacts and delete them when the task ends.
- **Live discovery**: `gh repo list thedavidweng --source --no-archived`

## Engineering OS and Infrastructure

| Repo | Path | Visibility | Stack | Purpose |
| --- | --- | --- | --- | --- |
| `home` | `.` | Public | Shell / Mise | Personal Engineering OS, templates, audit scripts |
| `.github` | `../.github` | Public | GitHub Actions | Reusable workflows (`dependabot-automerge`, `release-please`, `workflow-lint`) |
| `free-agent-action` | `../free-agent-action` | Public | GitHub Actions / Shell | Action that runs a free AI model on a prompt and returns text, JSON or a patch |
| `skills` | `../skills` | Public | Markdown / Shell | Global reusable agent `SKILL.md` workflows |
| `dotfiles` | `../dotfiles` | Private | Chezmoi | Workstation setup (`Brewfile`, `mise`, shell, git config) |
| `infra` | `../infra` | Private | Docker Compose | Server stacks and GitOps deployments |
| `dnscontrol` | `../dnscontrol` | Private | JS / DNSControl | Cloudflare DNS as Code |
| `homebrew-tap` | `../homebrew-tap` | Public | Ruby / Homebrew | Homebrew tap for first-party macOS apps and CLIs |
| `homebrew-unsigned-tap` | `../homebrew-unsigned-tap` | Public | Ruby / Python | Unofficial Homebrew tap for Gatekeeper-disabled casks |
| `memory-wiki` | `../memory-wiki` | Private | Markdown | Personal knowledge base |
| `memory-wiki-site` | `../memory-wiki-site` | Private | TypeScript / Quartz | Private site for `memory-wiki` |

## Go CLIs and Sync Tools

| Repo | Path | Visibility | Stack | Purpose |
| --- | --- | --- | --- | --- |
| `canvas-cli` | `../canvas-cli` | Public | Go / Cobra | Agent-friendly Canvas LMS CLI |
| `jobs-cli` | `../jobs-cli` | Public | Go / Cobra | Agent-native job search and application CLI |
| `qualtrics-cli` | `../qualtrics-cli` | Public | Go / Cobra | Qualtrics CLI and offline survey compiler |
| `beli-cli` | `../beli-cli` | Public | Go / Cobra | Local, agent-friendly Beli CLI |
| `zenodo-cli` | `../zenodo-cli` | Public | Go / Cobra | Zenodo CLI and InvenioRDM client |
| `flickr-cli` | `../flickr-cli` | Public | Go / Cobra | Flickr management and backup CLI |
| `monarchmoney-cli` | `../monarchmoney-cli` | Public | Go / Cobra | Monarch Money CLI |
| `money` | `../money` | Public | Go | Local-first personal finance backend |
| `tg-drive` | `../tg-drive` | Public | Go | Telegram channel file tree and backup |
| `amazon-photos` | `../amazon-photos` | Public | Go | Amazon Photos SDK and CLI (`aphotos`) |
| `immich-amazon-sync` | `../immich-amazon-sync` | Public | Go | One-way sync from Immich to Amazon Photos |
| `rainforest` | `../rainforest` | Public | Go | Cross-platform desktop client for Amazon Photos |
| `any2jb` | `../any2jb` | Public | Go / TS | Cross-platform Blu-ray/JB tool and desktop UI |

## Desktop, Native, and Web Apps

| Repo | Path | Visibility | Stack | Purpose |
| --- | --- | --- | --- | --- |
| `openkara` | `../openkara` | Public | Go / MyGo | Desktop karaoke app with local AI stem separation |
| `openkara-mobile` | `../openkara-mobile` | Public | Go / MyGo | OpenKara for phones and tablets, on the shared core in `openkara` |
| `openkara-sources` | `../openkara-sources` | Public | JavaScript | Official OpenKara streaming sources and the kit they are written with |
| `openkara-source-template` | `../openkara-source-template` | Public | JavaScript | Template for writing an OpenKara streaming source |
| `openkara-models` | `../openkara-models` | Public | Python | ONNX model conversion pipeline for OpenKara |
| `openloop` | `../openloop` | Public | Swift / TS | Local ACE-Step music generation desktop app |
| `anmote` | `../anmote` | Private | Rust | Remote control and desktop companion app |
| `sukiru` | `../sukiru` | Public | Swift / SwiftUI | Native macOS skill inspector and manager |
| `apple-say` | `../apple-say` | Public | Swift / SwiftUI | Native macOS offline TTS |
| `vapourfly` | `../vapourfly` | Public | Rust | Steam library playlist manager and GUI |
| `sdf-flash-gui` | `../sdf-flash-gui` | Public | Rust | Optical drive firmware dump/flash GUI |
| `archive-media-drive` | `../archive-media-drive` | Public | C# | Media archive provider for Emby/Jellyfin/Kodi |
| `deckpad` | `../deckpad` | Public | Python / TS | Decky plugin |
| `strudel-tui` | `../strudel-tui` | Public | TypeScript | Terminal live coding interface for Strudel |
| `lyric-romanizer` | `../lyric-romanizer` | Public | TypeScript | Multi-script lyric detection and romanization |
| `opencard-db` | `../opencard-db` | Public | TypeScript | Credit card metadata and Cloudflare Workers API |
| `adp-calendar` | `../adp-calendar` | Public | TypeScript | Sync ADP schedule to Google Calendar |
| `metrix-bar` | `../metrix-bar` | Public | JavaScript | Metrix.Bar dashboards |
| `rackix` | `../rackix` | Private | TypeScript | Purchasing, sales, inventory, and settlement app |
| `ridewatch` | `../ridewatch` | Private | Swift | iOS app |
| `ridewatch-builds` | `../ridewatch-builds` | Public | Python | Public signed iOS build automation |
| `libremkv` | `../libremkv` | Private | Rust | Optical media tool |
| `fatal-drive` | `../fatal-drive` | Private | JS / WebGPU | Browser vehicle combat game |
| `club-kitchen-app` | `../club-kitchen-app` | Private | TypeScript | Web application |
| `leonida-radio` | `../leonida-radio` | Private | TypeScript | Web application |
| `rollpick` | `../rollpick` | Public | Swift / AppKit | Native macOS photo culling |
| `gingerbread-village` | `../gingerbread-village` | Public | TypeScript / Three.js | Interactive 3D gingerbread village |
| `grasp-api` | `../grasp-api` | Public | Python / OpenAPI | Unofficial OpenAPI specification for Grasp Cloud ERP |
| `redlined` | `../redlined` | Public | Python / JS | Document / diff tooling |
| `biliarchiver-tgbot` | `../biliarchiver-tgbot` | Public | JavaScript | Bilibili archiver Telegram bot |
| `human-rlhf` | `../human-rlhf` | Public | TypeScript | Human preference evaluation web app |
| `shopify-apm` | `../shopify-apm` | Private | HTML / JS | Shopify Catalog + UCP prototype |

## Console and Hardware

| Repo | Path | Visibility | Stack | Purpose |
| --- | --- | --- | --- | --- |
| `kaiupdater` | `../kaiupdater` | Public | C++ | Decentralized Switch 2 homebrew update manager |
| `kaibench` | `../kaibench` | Public | C++ | Benchmark suite |
| `kailocale` | `../kailocale` | Public | C++ | Native Switch 2 system language switcher |
| `wiliwili-plus` | `../wiliwili-plus` | Public (fork) | C++ | Active Switch / cross-platform media player |
| `orbiscast` | `../orbiscast` | Public | C | On-console PlayStation RTMP/HTTP broadcaster |
| `ns2-drive-uploader` | `../ns2-drive-uploader` | Private | C / C++ | Switch 2 NRO uploader to Google Drive |
| `ghostlock-z3q` | `../ghostlock-z3q` | Public | C | Research kit for Galaxy S20 Ultra (`z3q`) |

## Sites, Media, and Misc

| Repo | Path | Visibility | Stack | Purpose |
| --- | --- | --- | --- | --- |
| `site` | `../site` | Public | Vue / VitePress | CLI landing pages and documentation |
| `blog` | `../blog` | Public | TypeScript / Astro | Bilingual static blog |
| `david-weng-portfolio` | `../david-weng-portfolio` | Public | TypeScript | Portfolio website |
| `landing-page` | `../landing-page` | Private | TypeScript | Landing page project |
| `thedavidweng.github.io` | `../thedavidweng.github.io` | Public | HTML | GitHub Pages root |
| `playlog` | `../playlog` | Public | TypeScript / Bun | File-first game library, playtime tracker, and `@ChannelGWD` recording archive |
| `deck-work` | `../deck-work` | Private | TypeScript | Slide decks |
| `video-work` | `../video-work` | Private | HTML | HyperFrames video compositions |
| `folio-2025` | `../folio-2025` | Private | JavaScript | Archived 2025 portfolio draft |
| `stash-plugins` | `../stash-plugins` | Public | Python | Stash plugins |
| `hermes-dashboard-theme-porcelain` | `../hermes-dashboard-theme-porcelain` | Public | Shell | Porcelain theme for Hermes Agent dashboard |
| `awesome-game-translations` | `../awesome-game-translations` | Public | Markdown | Curated list of game translation projects |
| `tvOS-ipa` | `../tvOS-ipa` | Public | HTML | Decrypted tvOS IPA source |
| `thedavidweng` | `../thedavidweng` | Public | Markdown | GitHub profile README |
