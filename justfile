#!/usr/bin/env just --justfile

# -----------------------------------------------------------------------------
# Configuration
# -----------------------------------------------------------------------------
set default-list := true
set shell := ["bash", "-euo", "pipefail", "-c"]
set quiet

set positional-arguments

image := "mebmcd/nvim:latest"

# Newest non-empty commit at or below the working copy (falls back to git)
sha := `jj log --no-graph -r 'heads(::@ ~ empty())' -T commit_id 2>/dev/null || git rev-parse HEAD`

# -----------------------------------------------------------------------------
# Jobs
# -----------------------------------------------------------------------------

# Install the tools pinned in mise.toml
[group('setup')]
setup:
  mise install

# Check Lua formatting, then smoke-test startup on a few filetypes
[group('check')]
check:
  stylua --check init.lua lua/ docker/
  scripts/smoke.sh init.lua 3000 'filetype: lua' 'treesitter: lua' 'lsp: lua_ls'
  scripts/smoke.sh scripts/smoke.sh 3000 'filetype: sh' 'treesitter: bash' 'lsp: bashls'
  scripts/smoke.sh tests/fixtures/roles/web/tasks/main.yml 3000 'filetype: yaml.ansible'
  scripts/smoke.sh tests/fixtures/deploy.gitlab-ci.yml 0 'filetype: yaml.gitlab'

# Build all targets for amd64 and arm64
[group('docker')]
bake:
  CI_COMMIT_SHA={{sha}} docker buildx bake

# Build all targets and push them to the registry
[group('docker')]
push: _clean
  CI_COMMIT_SHA={{sha}} docker buildx bake --push

# Run neovim in the published image with the current directory mounted
[group('docker')]
run *args:
  docker run --rm -it -v "$PWD:/builds" {{image}} nvim "$@"

# Open a shell in the published image
[group('docker')]
shell:
  docker run --rm -it -v "$PWD:/builds" {{image}} bash

# Fail if there are uncommitted changes, so pushed tags match a real commit
_clean:
  if command -v jj >/dev/null && jj root >/dev/null 2>&1; then \
    [[ "$(jj log --no-graph -r @ -T empty)" == true ]]; \
  else \
    [[ -z "$(git status --porcelain)" ]]; \
  fi || { echo "error: uncommitted changes; commit before pushing images" >&2; exit 1; }
