-- Terminal multiplexer helpers: tmux when $TMUX is set, Rex when $REX_BLOCK is.

local M = {}

local in_tmux = vim.env.TMUX ~= nil
local in_rex = vim.env.REX_BLOCK ~= nil and not in_tmux

local wincmd = { left = 'h', down = 'j', up = 'k', right = 'l' }
local tmux_dir = { left = 'L', down = 'D', up = 'U', right = 'R' }
local tmux_edge = { left = 'pane_at_left', down = 'pane_at_bottom', up = 'pane_at_top', right = 'pane_at_right' }

-- Move to the window in DIR; at nvim's edge, move to the next pane. In tmux,
-- stay put when the window is zoomed or the pane is at the edge (no wrap), and
-- save the buffer before leaving.
function M.navigate(dir)
  local win = vim.api.nvim_get_current_win()
  vim.cmd('wincmd ' .. wincmd[dir])
  if vim.api.nvim_get_current_win() ~= win then
    return
  end
  if in_tmux then
    local flags = vim.fn.system({ 'tmux', 'display-message', '-p', '#{window_zoomed_flag}#{' .. tmux_edge[dir] .. '}' })
    if vim.trim(flags) == '00' then
      vim.cmd('silent! update')
      vim.fn.system({ 'tmux', 'select-pane', '-' .. tmux_dir[dir] })
    end
  elseif in_rex then
    vim.fn.jobstart(
      { 'rex', 'do', '-s', vim.env.REX_SESSION, '-b', vim.env.REX_BLOCK, 'rexkit_focus', 'direction=' .. dir, 'force=true' },
      { detach = true }
    )
  end
end

function M.navigate_previous()
  if in_tmux then
    vim.fn.system({ 'tmux', 'select-pane', '-l' })
  else
    vim.cmd('wincmd p')
  end
end

-- Open a shell pane below (or to the RIGHT) taking PCT percent, in DIR.
function M.split(pct, dir, right)
  dir = dir or vim.fn.getcwd()
  if in_tmux then
    vim.fn.system({ 'tmux', 'splitw', right and '-h' or '-v', '-l', pct .. '%', '-c', dir })
  elseif in_rex then
    vim.fn.system({
      'rex',
      'split',
      '-s',
      vim.env.REX_SESSION,
      '-b',
      vim.env.REX_BLOCK,
      '--split=' .. (right and 'right' or 'below'),
      '--ratio',
      tostring(pct),
      '-c',
      dir,
    })
  else
    vim.notify('Not in tmux or Rex', vim.log.levels.WARN)
  end
end

return M
