#!/usr/bin/env bash
# Headless smoke test: start nvim with the config in this checkout (not
# ~/.config/nvim, so a jj workspace tests its own change), open a file, report
# startup errors, attached LSP clients and the Treesitter language
# highlighting the buffer. Safe inside the agent sandbox: state/cache go to a
# temp dir, no swap or ShaDa files are written.
# Usage: scripts/smoke.sh [-q] [file] [wait_ms] [expected_line...]
# Each expected_line must appear exactly in the report, such as
# 'treesitter: lua' or 'filetype: yaml.ansible'. With -q, the report is
# printed only on failure; either way the last line is ok or FAIL.
set -euo pipefail

quiet=
if [[ ${1:-} == -q ]]; then
  quiet=1
  shift
fi
file=${1:-}
wait_ms=${2:-5000}
shift $(($# < 2 ? $# : 2))
tmp=$(mktemp -d "${TMPDIR:-/tmp}/nvim-smoke.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/config"
ln -s "$(cd "$(dirname "$0")/.." && pwd)" "$tmp/config/nvim"

lua="vim.wait(${wait_ms}, function() return #vim.lsp.get_clients({ bufnr = 0 }) > 0 end)
vim.wait(500)
local names = vim.tbl_map(function(c) return c.name end, vim.lsp.get_clients({ bufnr = 0 }))
local hl = vim.treesitter.highlighter.active[vim.api.nvim_get_current_buf()]
io.stdout:write('filetype: ', vim.bo.filetype, '\nlsp: ', table.concat(names, ', '), '\n')
io.stdout:write('treesitter: ', hl and hl.tree:lang() or 'off', '\n')
io.stdout:write('messages:\n', vim.fn.execute('messages'), '\n')"

out=$(XDG_CONFIG_HOME="$tmp/config" XDG_STATE_HOME="$tmp/state" XDG_CACHE_HOME="$tmp/cache" \
  nvim --headless -n -i NONE ${file:+"$file"} -c "lua $lua" -c 'qa!' 2>&1)
name="smoke ${file:-(no file)}"
[[ -n $quiet ]] || echo "$out"

fail() {
  [[ -z $quiet ]] || echo "$out"
  echo "FAIL    $name: $1" >&2
  exit 1
}
if grep -qE '(^|[^a-z])(Error|E[0-9]+:)' <<<"$out"; then
  fail 'errors in the report'
fi
for line in "$@"; do
  grep -qxF "$line" <<<"$out" || fail "expected '$line'"
done

field() { sed -n "s/^$1: //p" <<<"$out"; }
lsp=$(field lsp)
echo "ok      $name: filetype $(field filetype), treesitter $(field treesitter), lsp ${lsp:-none}"
