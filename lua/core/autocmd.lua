vim.api.nvim_create_autocmd({ 'BufWinEnter' }, {
  -- group = 'userconfig',
  desc = 'return cursor to where it was last time closing the file',
  pattern = '*',
  command = 'silent! normal! g`"zv',
})

function _G.set_terminal_keymaps()
  local opts = { buffer = 0 }
  vim.keymap.set('t', '<esc>', [[<C-\><C-n>]], opts)
  vim.keymap.set('t', 'jk', [[<C-\><C-n>]], opts)
  vim.keymap.set('t', '<M-h>', [[<Cmd>TmuxNavigateLeft<CR>]], opts)
  vim.keymap.set('t', '<M-j>', [[<Cmd>TmuxNavigateDown<CR>]], opts)
  vim.keymap.set('t', '<M-k>', [[<Cmd>TmuxNavigateUp<CR>]], opts)
  vim.keymap.set('t', '<M-l>', [[<Cmd>TmuxNavigateRight<CR>]], opts)
  vim.keymap.set('t', '<M-w>', [[<C-\><C-n><C-w>]], opts)
end

-- Disable markdown render
-- vim.cmd([[autocmd BufRead,BufNewFile *.md RenderMarkdown disable]])

-- Markdown/JSON: show all characters
vim.api.nvim_create_autocmd('FileType', {
  pattern = { 'markdown', 'json', 'jsonc', 'json5' },
  callback = function()
    vim.opt_local.conceallevel = 0
  end,
})

-- Markdown: <CR> follows links and file names, <BS> goes back.
-- Jumps are recorded on the tag stack, so <BS> is :pop (and <C-t> works too).

-- <BS> pops the tag stack when there is somewhere to go back to, else acts as normal
local function set_back_map(buf)
  vim.keymap.set('n', '<BS>', function()
    return vim.fn.gettagstack().curidx > 1 and '<Cmd>pop<CR>' or '<BS>'
  end, { buffer = buf, expr = true, desc = 'back to previous link' })
end

-- Open a file, or a directory in oil. Opening directories with :edit lets other
-- directory hijackers (snacks explorer) grab a reused directory buffer.
local function open_path(path)
  local ok, oil = pcall(require, 'oil')
  if ok and vim.fn.isdirectory(path) == 1 then
    oil.open(path)
  else
    vim.cmd.edit(vim.fn.fnameescape(path))
  end
end

-- Open file at lnum/col (1-based), record the jump, and give the target buffer <BS>
local function link_jump(file, lnum, col)
  local win = vim.api.nvim_get_current_win()
  local from = { vim.api.nvim_get_current_buf(), vim.fn.line('.'), vim.fn.col('.'), 0 }
  local tagname = vim.fn.expand('<cword>')
  if not pcall(open_path, file) then
    return
  end
  vim.fn.settagstack(win, { items = { { tagname = tagname, from = from } } }, 't')
  if lnum then
    pcall(vim.api.nvim_win_set_cursor, win, { lnum, math.max((col or 1) - 1, 0) })
  end
  set_back_map(0)
end

-- File name under the cursor: the whole `inline code` span if inside one, else <cfile>
local function file_under_cursor()
  local line = vim.api.nvim_get_current_line()
  local cur = vim.fn.col('.')
  local start = 1
  while true do
    local s, e, inner = line:find('`([^`]+)`', start)
    if not s then
      break
    end
    if cur >= s and cur <= e then
      return vim.trim(inner)
    end
    start = e + 1
  end
  return vim.fn.expand('<cfile>')
end

local function exists(path)
  return vim.fn.filereadable(path) == 1 or vim.fn.isdirectory(path) == 1
end

-- Resolve a file or directory name against the buffer's directory, the cwd, then the repo root
local function resolve_file(name)
  if name == '' then
    return nil
  end
  name = vim.fn.expand(name)
  if name:sub(1, 1) == '/' then
    return exists(name) and name or nil
  end
  local dirs = { vim.fn.expand('%:p:h'), vim.fn.getcwd(), vim.fs.root(0, '.git') }
  for _, dir in ipairs(dirs) do
    if dir then
      local path = vim.fs.normalize(dir .. '/' .. name)
      if exists(path) then
        return path
      end
    end
  end
end

local function follow_link()
  local file = resolve_file(file_under_cursor())
  if file then
    return link_jump(file)
  end
  vim.lsp.buf.definition({
    on_list = function(opts)
      local item = opts.items[1]
      if not item then
        return vim.notify('No link under cursor', vim.log.levels.INFO)
      end
      link_jump(item.filename, item.lnum, item.col)
    end,
  })
end

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'markdown',
  callback = function(args)
    vim.keymap.set('n', '<CR>', follow_link, { buffer = args.buf, desc = 'follow link or file name' })
    set_back_map(args.buf)
  end,
})

-- Directories open in oil; give every oil buffer <BS> so you can get back from it
vim.api.nvim_create_autocmd('FileType', {
  pattern = 'oil',
  callback = function(args)
    set_back_map(args.buf)
  end,
})

-- if you only want these mappings for toggle term use term://*toggleterm#* instead
vim.cmd('autocmd! TermOpen term://* lua set_terminal_keymaps()')

-- YAML

vim.cmd([[autocmd BufRead,BufNewFile *.yaml,*.yml set filetype=yaml]])
vim.cmd([[autocmd BufRead,BufNewFile *.gitlab-ci.yaml,*.gitlab-ci.yml set filetype=yaml.gitlab]])

-- Terraform

vim.cmd([[silent! autocmd! filetypedetect BufRead,BufNewFile *.tf]])
vim.cmd([[autocmd BufRead,BufNewFile *.hcl set filetype=hcl]])
vim.cmd([[autocmd BufRead,BufNewFile .terraformrc,terraform.rc set filetype=hcl]])
vim.cmd([[autocmd BufRead,BufNewFile *.tf,*.tfvars set filetype=terraform]])
vim.cmd([[autocmd BufRead,BufNewFile *.tofu set filetype=opentofu]])
vim.cmd([[autocmd BufRead,BufNewFile *.tfstate,*.tfstate.backup set filetype=json]])

vim.treesitter.language.register('terraform', { 'opentofu' })

-- vim.api.nvim_create_autocmd("FileType", {
--   callback = function(args)
--     pcall(vim.treesitter.start, args.buf)
--   end,
-- })
