# Repository Guidelines

## Project Structure & Module Organization

This repository is a personal Neovim configuration based on `nvim-starter-kit`.
`init.lua` bootstraps `lazy.nvim`, sets the leader key, loads plugin specs from
`lua/plugins/`, and then loads core modules from `lua/core/`.

- `lua/core/`: editor behavior such as options, mappings, autocmds, and final
  polish.
- `lua/plugins/`: one Lua file per plugin area, such as completion, formatting,
  LSP, colorscheme, and file picker configuration. LSP servers are configured
  and enabled only in `lua/plugins/lsp.lua`.
- `lazy-lock.json`: locked plugin versions; update intentionally after plugin
  changes.
- `spell/`: custom spelling additions.

## Build, Test, and Development Commands

There is no build step. `just setup` installs the tools pinned in `mise.toml`
(Neovim, stylua, the tree-sitter CLI); parser builds also need a C compiler.
Validate changes by starting Neovim with this config:

```sh
nvim
```

Useful Neovim commands:

```vim
:Lazy sync
:Lazy check
:checkhealth
:messages
```

Use `:Lazy sync` after changing plugin specs or lockfile state. Use
`:checkhealth` and `:messages` to catch runtime, provider, and plugin errors.

## Coding Style & Naming Conventions

Lua files use two-space indentation and return plain plugin spec tables where
applicable. Prefer single quotes for strings, matching the existing code. Keep
plugin concerns separated by file in `lua/plugins/`; add a new file only when a
configuration area is distinct enough to justify it.

Format Lua with `stylua` when available:

```sh
stylua init.lua lua/
```

Keep mappings, options, and autocmds in their existing `lua/core/` modules rather
than embedding them in unrelated plugin files.

## Testing Guidelines

Run `just check` before every commit: it checks formatting with stylua and
smoke-tests startup on a few filetypes, one `ok` or `FAIL` line per check.
`scripts/smoke.sh [-q] [file] [wait_ms] [expected_line...]` starts Neovim
headless (sandbox-safe) with the config in its own checkout, so a jj workspace
tests its change rather than `~/.config/nvim`. It opens the file, reports
startup errors, the filetype, attached LSP clients and the Treesitter language,
and fails unless each expected line (such as `'filetype: yaml.ansible'`)
appears. `-q` prints the report only on failure. Then exercise the affected
feature.
Run `just audit` (gitleaks over the tree and the full history) after changing
the Dockerfile, CI or anything that might hold a credential.
For plugin changes, run `:Lazy check` and confirm `lazy-lock.json` changes are
expected. For LSP or formatter updates, open a representative filetype and verify
the server or formatter attaches correctly.

## Change Guidelines

Use `jj` for source control. Inspect work with:

```sh
jj status
jj diff --git --color=never
jj log --limit 12
```

Set change descriptions with short imperative summaries, for example
`Update plugins`, `Reset plugins`, and `Add typescript to lsp config`. Follow
that style: keep the first line concise and describe the changed area.

No pull requests: this is the live config (`~/.config/nvim`), and a change
waiting on a branch doesn't take effect. Commit on top of `master` from your own
jj workspace and move `master` to the new commit; push `master` only when asked.
The user then rebases their working copy onto `master`. Put the affected modules
and the manual validation you did in the change description.

## Agent-Specific Instructions

Before editing, check `jj status` for user changes and avoid rewriting unrelated
config. Keep changes narrow, preserve the existing module layout, and do not
update `lazy-lock.json` unless plugin versions are intentionally changed.
