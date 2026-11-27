--_ Set leader key to space
vim.g.mapleader = ' '

local keymap = vim.keymap

-- General keymaps
keymap.set('i', 'jk', '<ESC>', { desc = 'exit insert mode' })
keymap.set('n', '<leader>w', '', { desc = 'write' })
keymap.set('n', '<leader>W', '', { desc = 'write' })
keymap.set('n', '<leader>ww', '<cmd>w<CR>', { desc = 'save' })
keymap.set('n', '<leader>Ww', '<cmd>w<CR>', { desc = 'save' })
keymap.set('n', '<leader>wq', '<cmd>wqa<CR>', { desc = 'save and quit' })
keymap.set('n', '<leader>Wq', '<cmd>wqa<CR>', { desc = 'save and quit' })
keymap.set('n', '<leader>wb', '<cmd>w<CR><cmd>bd<CR>', { desc = 'save and close buffer' })
keymap.set('n', '<leader>qQ', '<cmd>qa!<CR>', { desc = 'force quit' })
keymap.set('n', '<leader>qb', '<cmd>bd<CR>', { desc = 'quit buffer' })
keymap.set('n', '<leader>qq', '<cmd>qa<CR>', { desc = 'quit' })
keymap.set('n', '<leader>qr', '<cmd>checktime<CR>', { desc = 'check/reload changed file' })
keymap.set('n', '<leader>qs', '<cmd>close<CR>', { desc = 'close split' })
keymap.set('n', 'q', '<cmd>confirm q<CR>', { desc = 'quit window' })
keymap.set('n', 'Q', '<cmd>qa!<CR>', { desc = 'force quit' })
keymap.set('n', '<C-c>', '<cmd>:confirm qa<CR>', { desc = 'quit' })
keymap.set('n', '<C-d>', '<cmd>qa!<CR>', { desc = 'force quit' })
keymap.set('n', 'gx', '<cmd>!open <c-r><c-a><CR>', { desc = 'open URL under cursor' })
keymap.set('n', 'gb', '<cmd>bprev<CR>', { desc = 'previous buffer' })
keymap.set('n', 'gB', '<cmd>bnext<CR>', { desc = 'next buffer' })
-- Go back after following a link or jumping to a definition (pops the tag stack,
-- like <C-t>), skipping entries whose buffer has since been closed. With nothing
-- to go back to, <BS> moves left as usual.
keymap.set('n', '<BS>', function()
  local stack = vim.fn.gettagstack()
  local idx = stack.curidx - 1
  while idx >= 1 and vim.fn.bufexists(stack.items[idx].from[1]) == 0 do
    idx = idx - 1
  end
  if idx < 1 then
    return vim.cmd.normal({ vim.v.count1 .. '\8', bang = true })
  end
  vim.fn.settagstack(0, { curidx = idx + 1 }, 'a')
  vim.cmd('pop')
end, { desc = 'go back' })
-- keymap.set("n", "gq", "<cmd>bd<CR>", { desc = "close buffer" })
keymap.set('n', 't', '"tp', { desc = 'paste t register' })
keymap.set('n', 'T', '"tyy', { desc = 'copy t register' })
keymap.set({ 'n', 'x' }, 't', '"tp', { desc = 'paste t register' })
keymap.set('x', 'T', '"ty', { desc = 'copy selection to t register' })

-- User maps
keymap.set('n', '<leader>u2', '<cmd>set autoindent expandtab tabstop=2 shiftwidth=2<cr>', { desc = 'tab size 2' })
keymap.set('n', '<leader>u4', '<cmd>set autoindent expandtab tabstop=4 shiftwidth=4<cr>', { desc = 'tab size 4' })
keymap.set('n', '<leader>u8', '<cmd>set autoindent expandtab tabstop=8 shiftwidth=8<cr>', { desc = 'tab size 8' })
keymap.set('n', '<leader>uS', '<cmd>set noscrollbind<cr>', { desc = 'stop scrollbind' })
keymap.set('n', '<leader>ub', function()
  vim.o.showtabline = vim.o.showtabline == 0 and 2 or 0
end, { desc = 'toggle buffer list' })
keymap.set('n', '<leader>uZ', function()
  Snacks.zen()
end, { desc = 'toggle zen mode' })
keymap.set('n', '<leader>us', '<cmd>set scrollbind<cr>', { desc = 'set scrollbind' })
keymap.set('n', '<leader>ut', function()
  Snacks.picker.diagnostics()
end, { desc = 'diagnostics' })
keymap.set('n', '<leader>uz', function()
  Snacks.toggle.dim():toggle()
end, { desc = 'toggle dim outside scope' })

-- Pane navigation across nvim windows and tmux/Rex panes (core/mux.lua)
local mux = require('core.mux')
keymap.set({ 'n', 'i' }, '<M-H>', function()
  mux.navigate('left')
end, { desc = 'navigate left' })
keymap.set({ 'n', 'i' }, '<M-J>', function()
  mux.navigate('down')
end, { desc = 'navigate down' })
keymap.set({ 'n', 'i' }, '<M-K>', function()
  mux.navigate('up')
end, { desc = 'navigate up' })
keymap.set({ 'n', 'i' }, '<M-L>', function()
  mux.navigate('right')
end, { desc = 'navigate right' })
keymap.set({ 'n', 'i' }, '<M-\\>', mux.navigate_previous, { desc = 'navigate previous' })

-- Buffer management
keymap.set('n', '<leader>bq', '<cmd>bd<CR>', { desc = 'close buffer' })
keymap.set('n', '<leader>bQ', '<cmd>bd!<CR>', { desc = 'force close buffer' })
keymap.set('n', '<leader>bn', '<cmd>enew<CR>', { desc = 'new buffer' })
keymap.set('n', '<leader>bo', '<cmd>%bd|e#|bd#<CR>', { desc = 'close other buffers' })
keymap.set('n', '[B', '<cmd>bfirst<CR>', { desc = 'first buffer' })
keymap.set('n', '[b', '<cmd>bprevious<CR>', { desc = 'previous buffer' })
keymap.set('n', ']b', '<cmd>bnext<CR>', { desc = 'next buffer' })
keymap.set('n', ']B', '<cmd>blast<CR>', { desc = 'last buffer' })

-- Tab management
keymap.set('n', '<leader>to', '<cmd>tabnew<CR>', { desc = 'open new tab' })
keymap.set('n', '<leader>tx', '<cmd>tabclose<CR>', { desc = 'close tab' })
keymap.set('n', '<leader>tq', '<cmd>tabclose<CR>', { desc = 'close tab' })
keymap.set('n', '<leader>tn', '<cmd>tabn<CR>', { desc = 'next tab' })
keymap.set('n', '<leader>tp', '<cmd>tabp<CR>', { desc = 'previous tab' })
keymap.set('n', ']t', '<cmd>tabn<CR>', { desc = 'next tab' })
keymap.set('n', '[t', '<cmd>tabp<CR>', { desc = 'previous tab' })

-- Split window management
keymap.set('n', '<leader>s\\', '<C-w>s', { desc = 'split horizontally' })
keymap.set('n', '<leader>s|', '<C-w>v', { desc = 'split vertically' })
keymap.set('n', '<leader>se', '<C-w>=', { desc = 'equal width split' })
keymap.set('n', '<leader>sq', '<cmd>close<CR>', { desc = 'close split' })
keymap.set('n', '<leader>sj', '<C-w>5-', { desc = 'increase split height' })
keymap.set('n', '<leader>sk', '<C-w>5+', { desc = 'decrease split height' })
keymap.set('n', '<leader>sl', '<C-w>>5', { desc = 'increase split width' })
keymap.set('n', '<leader>sh', '<C-w><5', { desc = 'decrease split width' })

-- quickfix keymaps
keymap.set('n', '<leader>xo', '<cmd>copen<cr>', { desc = 'open quickfix' })
keymap.set('n', '<leader>xf', '<cmd>cfirst<cr>', { desc = 'first quickfix item' })
keymap.set('n', '<leader>xn', '<cmd>cnext<cr>', { desc = 'next quickfix item' })
keymap.set('n', '<leader>xp', '<cmd>cprev<cr>', { desc = 'previous quickfix item' })
keymap.set('n', '<leader>xl', '<cmd>clast<cr>', { desc = 'last quickfix item' })
keymap.set('n', '<leader>xq', '<cmd>cclose<cr>', { desc = 'close quickfix' })
keymap.set('n', '[Q', '<cmd>cfirst<cr>', { desc = 'first quickfix item' })
keymap.set('n', '[q', '<cmd>cprev<cr>', { desc = 'previous quickfix item' })
keymap.set('n', ']q', '<cmd>cnext<cr>', { desc = 'next quickfix item' })
keymap.set('n', ']Q', '<cmd>clast<cr>', { desc = 'last quickfix item' })

-- location list keymaps
keymap.set('n', '<leader>Lo', '<cmd>lopen<cr>', { desc = 'open location list' })
keymap.set('n', '<leader>Lf', '<cmd>lfirst<cr>', { desc = 'first location list item' })
keymap.set('n', '<leader>Ln', '<cmd>lnext<cr>', { desc = 'next location list item' })
keymap.set('n', '<leader>Lp', '<cmd>lprev<cr>', { desc = 'previous location list item' })
keymap.set('n', '<leader>Ll', '<cmd>llast<cr>', { desc = 'last location list item' })
keymap.set('n', '<leader>Lc', '<cmd>lclose<cr>', { desc = 'open location list' })
keymap.set('n', '[L', '<cmd>lfirst<cr>', { desc = 'first location list item' })
keymap.set('n', '[l', '<cmd>lprev<cr>', { desc = 'previous location list item' })
keymap.set('n', ']l', '<cmd>lnext<cr>', { desc = 'next location list item' })
keymap.set('n', ']L', '<cmd>llast<cr>', { desc = 'last location list item' })

-- Vim-maximizer
keymap.set('n', '<leader>sm', function()
  Snacks.zen.zoom()
end, { desc = 'toggle maximize window' })

-- Terminal
local function buf_dir()
  return vim.fn.expand('%:p:h')
end
keymap.set('n', '<leader>r\\', function()
  mux.split(30, buf_dir())
end, { silent = true, desc = 'term horizontal' })
keymap.set('n', '<leader>r|', function()
  mux.split(30, buf_dir(), true)
end, { silent = true, desc = 'term vertical' })
keymap.set('n', '<leader>rw', function()
  mux.split(20)
end, { silent = true, desc = 'term working path' })
keymap.set('n', '<leader>rW', function()
  mux.split(50)
end, { silent = true, desc = 'term working path' })
keymap.set('n', '<leader>rb', function()
  mux.split(20, buf_dir())
end, { silent = true, desc = 'term buf path' })
keymap.set('n', '<leader>rB', function()
  mux.split(50, buf_dir())
end, { silent = true, desc = 'term buf path' })

-- -- Diff keymaps
-- keymap.set("n", "<leader>cc", "<cmd>diffput<CR>", { desc = "put diff" })
-- keymap.set("n", "<leader>cj", "<cmd>diffget 1<CR>", { desc = "get diff from left" })
-- keymap.set("n", "<leader>ck", "<cmd>diffget 3<CR>", { desc = "get diff from right" })
-- keymap.set("n", "<leader>cn", "]c", { desc = "next diff hunk" })
-- keymap.set("n", "<leader>cp", "[c", { desc = "previous diff hunk" })

-- Hunks: mini.diff, against @- in jj repos and the index in git repos (see
-- lua/plugins/mini.lua). mini.diff also maps ]h [h ]H [H, gh (stage) and gH
-- (reset). Staging is git only: jj has no index.
local function hunks_at_cursor(action)
  return function()
    local line = vim.fn.line('.')
    MiniDiff.do_hunks(0, action, { line_start = line, line_end = line })
  end
end
keymap.set('n', ']g', function()
  MiniDiff.goto_hunk('next')
end, { desc = 'next hunk' })
keymap.set('n', '[g', function()
  MiniDiff.goto_hunk('prev')
end, { desc = 'previous hunk' })
keymap.set('n', '<leader>gp', function()
  MiniDiff.toggle_overlay(0)
end, { desc = 'toggle diff overlay' })
keymap.set('n', '<leader>gd', function()
  MiniDiff.toggle_overlay(0)
end, { desc = 'toggle diff overlay' })
keymap.set('n', '<leader>gh', hunks_at_cursor('reset'), { desc = 'reset hunk' })
keymap.set('n', '<leader>gr', function()
  MiniDiff.do_hunks(0, 'reset')
end, { desc = 'reset buffer' })
keymap.set('n', '<leader>gs', hunks_at_cursor('apply'), { desc = 'stage hunk (git)' })
keymap.set('n', '<leader>gS', function()
  MiniDiff.do_hunks(0, 'apply')
end, { desc = 'stage buffer (git)' })

-- Git history: snacks (git only)
keymap.set('n', '<leader>gb', function()
  Snacks.git.blame_line()
end, { desc = 'git blame line' })
keymap.set('n', '<leader>gB', function()
  Snacks.git.blame_line({ count = 50 })
end, { desc = 'git blame line, more history' })
keymap.set('n', '<leader>gD', function()
  Snacks.picker.git_diff()
end, { desc = 'git diff hunks' })
keymap.set('n', '<leader>gH', function()
  Snacks.picker.git_log_file()
end, { desc = 'git file history' })

-- Plugin Manager
keymap.set('n', '<leader>pi', function()
  require('lazy').install()
end, { desc = 'plugins Install' })
keymap.set('n', '<leader>ps', function()
  require('lazy').home()
end, { desc = 'plugins Status' })
keymap.set('n', '<leader>pS', function()
  require('lazy').sync()
end, { desc = 'plugins Sync' })
keymap.set('n', '<leader>pu', function()
  require('lazy').check()
end, { desc = 'plugins Check Updates' })
keymap.set('n', '<leader>pU', function()
  require('lazy').update()
end, { desc = 'plugins Update' })
keymap.set('n', '<leader>pm', '<cmd>Mason<CR>', { desc = 'mason Status' })

-- Vim options
keymap.set('n', '<leader>uA', '<cmd>FormatEnable<CR>', { desc = 'enable auto format' })
keymap.set('n', '<leader>ua', '<cmd>FormatDisable<CR>', { desc = 'disable auto format' })

-- LSP
keymap.set('n', 'gd', '<cmd>lua vim.lsp.buf.definition()<CR>', { desc = 'definition' })
keymap.set('n', 'gD', '<cmd>lua vim.lsp.buf.declaration()<CR>', { desc = 'definition' })
keymap.set('n', '<leader>vf', '<cmd>lua vim.lsp.buf.format({async = true})<CR>', { desc = 'format' })
keymap.set('v', '<leader>vf', '<cmd>lua vim.lsp.buf.format({async = true})<CR>', { desc = 'format' })
keymap.set('v', '<leader>vs', ':sort<CR>', { desc = 'sort' })

keymap.set('n', 'gl', "<cmd>lua vim.diagnostic.open_float({ scope = 'line' })<CR>", { desc = 'line diagnostics' })

keymap.set({ 'n', 'v' }, '<leader>v', '', { desc = 'lsp' })
keymap.set('n', '<leader>v<enter>', '<cmd>lua vim.lsp.buf.document_symbol()<CR>', { desc = 'outline / document symbols' })
keymap.set('n', '<leader>vh', '<cmd>lua vim.lsp.buf.references()<CR>', { desc = 'lsp references' })
keymap.set({ 'n', 'v' }, '<leader>va', '<cmd>lua vim.lsp.buf.code_action()<CR>', { desc = 'code action' })
keymap.set('n', '<leader>vr', '<cmd>lua vim.lsp.buf.rename()<CR>', { desc = 'rename' })
keymap.set('n', '<leader>vR', '<cmd>lua vim.lsp.buf.rename()<CR>', { desc = 'rename project' })

keymap.set('n', '<leader>vd', '<cmd>lua vim.lsp.buf.definition()<CR>', { desc = 'definition' })
keymap.set('n', '<leader>vD', '<cmd>lua vim.lsp.buf.definition()<CR>', { desc = 'goto definition' })
keymap.set('n', '<leader>vt', '<cmd>lua vim.lsp.buf.type_definition()<CR>', { desc = 'type definition' })
keymap.set('n', '<leader>vT', '<cmd>lua vim.lsp.buf.type_definition()<CR>', { desc = 'goto type definition' })

keymap.set('n', '<leader>vl', "<cmd>lua vim.diagnostic.open_float({ scope = 'line' })<CR>", { desc = 'line diagnostics' })
keymap.set('n', '<leader>vb', '<cmd>lua vim.diagnostic.setloclist({ open = true })<CR>', { desc = 'buf diagnostics' })
keymap.set('n', '<leader>vw', '<cmd>lua vim.diagnostic.setqflist({ open = true })<CR>', { desc = 'workspace diagnostics' })
keymap.set('n', '<leader>vC', "<cmd>lua vim.diagnostic.open_float({ scope = 'cursor' })<CR>", { desc = 'cursor diagnostics' })

keymap.set('n', '<leader>vk', '<cmd>lua vim.lsp.buf.hover()<CR>', { desc = 'hover doc' })
keymap.set('n', '<leader>vK', '<cmd>lua vim.lsp.buf.hover()<CR>', { desc = 'hover doc' })

keymap.set('n', '<leader>vi', '<cmd>lua vim.lsp.buf.incoming_calls()<CR>', { desc = 'incoming calls' })
keymap.set('n', '<leader>vo', '<cmd>lua vim.lsp.buf.outgoing_calls()<CR>', { desc = 'outgoing calls' })

keymap.set('n', '[e', '<cmd>lua vim.diagnostic.jump({ count = -1, float = true })<CR>', { desc = 'previous diagnostic' })
keymap.set('n', ']e', '<cmd>lua vim.diagnostic.jump({ count = 1, float = true })<CR>', { desc = 'next diagnostic' })

keymap.set('n', '<leader>fj', function()
  local root = vim.fs.root(0, '.jj') or vim.fn.getcwd()
  local res = vim.system({ 'jj', '--no-pager', '-R', root, 'diff', '--name-only' }, { text = true }):wait()
  if res.code ~= 0 then
    return vim.notify('jj diff failed: ' .. (res.stderr or ''), vim.log.levels.WARN)
  end
  local items = {}
  for _, name in ipairs(vim.split(res.stdout, '\n', { trimempty = true })) do
    table.insert(items, { text = name, file = vim.fs.joinpath(root, name) })
  end
  Snacks.picker.pick({ title = 'jj changed files', items = items, format = 'file' })
end, { desc = 'jj changed files' })

vim.keymap.set('n', '<Esc>', function()
  vim.cmd.nohlsearch()
  vim.fn.setreg('/', '')
end, {
  desc = 'Clear search highlight',
  silent = true,
  noremap = true,
})

-- jj changed lines: mini.diff hunks, which diff against @- in jj repos
keymap.set('n', ']j', function()
  MiniDiff.goto_hunk('next')
end, { desc = 'next jj change' })
keymap.set('n', '[j', function()
  MiniDiff.goto_hunk('prev')
end, { desc = 'previous jj change' })
keymap.set('n', '[J', function()
  MiniDiff.goto_hunk('first')
end, { desc = 'first jj change' })
keymap.set('n', ']J', function()
  MiniDiff.goto_hunk('last')
end, { desc = 'last jj change' })
