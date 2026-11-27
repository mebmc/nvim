-- Terminal multiplexer helpers: tmux when $TMUX is set, Rex when $REX_BLOCK is.

local M = {}

local in_tmux = vim.env.TMUX ~= nil
local in_rex = vim.env.REX_BLOCK ~= nil and not in_tmux

local wincmd = { left = 'h', down = 'j', up = 'k', right = 'l' }
local tmux_cmd = { left = 'Left', down = 'Down', up = 'Up', right = 'Right' }

-- Move to the window in DIR; at nvim's edge, move to the next pane.
function M.navigate(dir)
  if in_tmux then
    vim.cmd('TmuxNavigate' .. tmux_cmd[dir])
    return
  end
  local win = vim.api.nvim_get_current_win()
  vim.cmd('wincmd ' .. wincmd[dir])
  if in_rex and vim.api.nvim_get_current_win() == win then
    vim.fn.jobstart(
      { 'rex', 'do', '-s', vim.env.REX_SESSION, '-b', vim.env.REX_BLOCK, 'rexkit_focus', 'direction=' .. dir, 'force=true' },
      { detach = true }
    )
  end
end

function M.navigate_previous()
  if in_tmux then
    vim.cmd('TmuxNavigatePrevious')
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
