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

-- Markdown: <CR> follows links and file names. Jumps are recorded on the tag
-- stack, so the global <BS> mapping (core/mappings.lua) goes back.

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

-- Open file at lnum/col (1-based) and record the jump on the tag stack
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

-- Tool names that open their config file when no file has that name
local file_aliases = {
  just = { 'justfile', 'Justfile', '.justfile' },
  make = { 'Makefile', 'makefile', 'GNUmakefile' },
  docker = { 'Dockerfile' },
  mise = { 'mise.toml', '.mise.toml' },
  npm = { 'package.json' },
  cargo = { 'Cargo.toml' },
}

-- Resolve a file or directory name against the buffer's directory, the cwd, then
-- the repo root; then try file_aliases for the name in the same places
local function resolve_file(name)
  if name == '' then
    return nil
  end
  name = vim.fn.expand(name)
  if name:sub(1, 1) == '/' then
    return exists(name) and name or nil
  end
  local dirs = { vim.fn.expand('%:p:h'), vim.fn.getcwd(), vim.fs.root(0, '.git') }
  local candidates = { name }
  vim.list_extend(candidates, file_aliases[name] or {})
  for _, candidate in ipairs(candidates) do
    for _, dir in ipairs(dirs) do
      if dir then
        local path = vim.fs.normalize(dir .. '/' .. candidate)
        if exists(path) then
          return path
        end
      end
    end
  end
end

-- Web URL under the cursor: a [text](url) link anywhere on it, or a bare URL
local function url_under_cursor()
  local line = vim.api.nvim_get_current_line()
  local cur = vim.fn.col('.')
  local patterns = { '%[[^%]]*%]%((https?://[^%s%)]+)[^%)]*%)', '(https?://[^%s%)>%]`\'"]+)' }
  for _, pattern in ipairs(patterns) do
    local start = 1
    while true do
      local s, e, url = line:find(pattern, start)
      if not s then
        break
      end
      if cur >= s and cur <= e then
        return (url:gsub('[.,;:!?]+$', ''))
      end
      start = e + 1
    end
  end
end

-- GitHub-style heading anchor: lowercase, drop punctuation, spaces to hyphens
local function heading_slug(text)
  return (text:lower():gsub('[^%w%s_-]', ''):gsub('%s', '-'))
end

-- Line number of the heading in path whose slug matches anchor (outside code fences)
local function find_heading(path, anchor)
  local ok, lines = pcall(vim.fn.readfile, path)
  if not ok then
    return nil
  end
  local want = heading_slug(vim.trim(anchor))
  local in_fence = false
  for lnum, line in ipairs(lines) do
    if line:match('^%s*```') or line:match('^%s*~~~') then
      in_fence = not in_fence
    elseif not in_fence then
      local text = line:match('^%s*#+%s+(.-)%s*#*%s*$')
      if text and heading_slug(text) == want then
        return lnum
      end
    end
  end
end

-- File link with an optional #anchor; `name` may omit the .md extension
local function resolve_link(name)
  local base, anchor = name:match('^(.-)#(.+)$')
  base = base or name
  local file
  if base == '' then
    file = vim.api.nvim_buf_get_name(0)
  else
    file = resolve_file(base) or (not base:match('%.md$') and resolve_file(base .. '.md'))
  end
  if not file or file == '' then
    return nil
  end
  return file, anchor and find_heading(file, anchor)
end

local function follow_link()
  local url = url_under_cursor()
  if url then
    return vim.ui.open(url)
  end
  local file, lnum = resolve_link(file_under_cursor())
  if file then
    return link_jump(file, lnum)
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
  end,
})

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

-- Spelling: Neovim reads the compiled .add.spl, not the .add word list, and
-- only zg rebuilds it. Rebuild at startup when it's missing (it's git-ignored,
-- so a fresh clone has none) or older than the list (a pull or hand edit).
for _, add in ipairs(vim.split(vim.o.spellfile, ',', { trimempty = true })) do
  local add_time = vim.fn.getftime(add)
  if add_time >= 0 and vim.fn.getftime(add .. '.spl') < add_time then
    local ok, err = pcall(vim.cmd, 'silent mkspell! ' .. vim.fn.fnameescape(add))
    if not ok then
      vim.notify('mkspell failed for ' .. add .. ': ' .. err, vim.log.levels.WARN)
    end
  end
end
