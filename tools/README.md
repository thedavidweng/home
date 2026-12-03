# Tools

Prefer upstream precompiled binaries over custom scripts:

- System apps and CLIs: Homebrew (`brew` / `cask`), tracked in the private `dotfiles` `Brewfile`.
- Language runtimes and linters: `mise` (`mise.toml` per project, global defaults in `dotfiles`).
- Python CLI tools: `uv tool` (ephemeral runs via `uvx`).
- Git hooks: `hk` with `hk.pkl`.

Add a standalone helper here only when no upstream tool covers the workflow.
