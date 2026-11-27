#!/usr/bin/env bash
# Headless smoke test: start nvim with this config, open a file, report
# startup errors, attached LSP clients and the Treesitter language
# highlighting the buffer. Safe inside the agent sandbox: state/cache go to a
# temp dir, no swap or ShaDa files are written.
# Usage: scripts/smoke.sh [file] [wait_ms] [expected_treesitter_lang]
# With expected_treesitter_lang set, fail unless Treesitter highlights the
# file with that language.
set -euo pipefail

file=${1:-}
wait_ms=${2:-5000}
expect_ts=${3:-}
tmp=$(mktemp -d "${TMPDIR:-/tmp}/nvim-smoke.XXXXXX")
trap 'rm -rf "$tmp"' EXIT

lua="vim.wait(${wait_ms}, function() return #vim.lsp.get_clients({ bufnr = 0 }) > 0 end)
vim.wait(500)
local names = vim.tbl_map(function(c) return c.name end, vim.lsp.get_clients({ bufnr = 0 }))
local hl = vim.treesitter.highlighter.active[vim.api.nvim_get_current_buf()]
io.stdout:write('filetype: ', vim.bo.filetype, '\nlsp: ', table.concat(names, ', '), '\n')
io.stdout:write('treesitter: ', hl and hl.tree:lang() or 'off', '\n')
io.stdout:write('messages:\n', vim.fn.execute('messages'), '\n')"

out=$(XDG_STATE_HOME="$tmp/state" XDG_CACHE_HOME="$tmp/cache" \
  nvim --headless -n -i NONE ${file:+"$file"} -c "lua $lua" -c 'qa!' 2>&1)
echo "$out"

if grep -qE '(^|[^a-z])(Error|E[0-9]+:)' <<<"$out"; then
  echo 'smoke: FAIL (errors above)' >&2
  exit 1
fi
if [[ -n $expect_ts ]] && ! grep -qx "treesitter: $expect_ts" <<<"$out"; then
  echo "smoke: FAIL (expected treesitter: $expect_ts)" >&2
  exit 1
fi
echo 'smoke: OK'
