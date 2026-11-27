local opt = vim.opt

-- Session Management
opt.sessionoptions = 'blank,buffers,curdir,folds,help,tabpages,winsize,winpos,terminal,localoptions'

-- Line Numbers
opt.relativenumber = true
opt.number = true

-- Tabs & Indentation
vim.opt.expandtab = true
vim.opt.tabstop = 2
vim.opt.softtabstop = 2
vim.opt.shiftwidth = 2
vim.opt.smartindent = true
vim.opt.autoindent = true

-- vim.bo.softtabstop = 4

-- -- Tabs & Indentation
-- opt.tabstop = 4
-- opt.shiftwidth = 4
-- opt.expandtab = true
-- opt.autoindent = true
-- vim.bo.softtabstop = 4

opt.switchbuf = 'useopen'

-- Line Wrapping
opt.wrap = true

-- Search Settings
opt.ignorecase = true
opt.smartcase = true

-- Cursor Line
opt.cursorline = true

-- Appearance
opt.termguicolors = true
opt.background = 'dark'
opt.signcolumn = 'yes'
vim.diagnostic.config({
  float = { border = 'rounded' }, -- add border to diagnostic popups
  virtual_text = { current_line = true }, -- full message only on the cursor line
  jump = {
    on_jump = function(diagnostic, bufnr)
      if diagnostic then
        vim.diagnostic.open_float({ bufnr = bufnr, scope = 'cursor', focus = false })
      end
    end,
  },
})

-- Backspace
opt.backspace = 'indent,eol,start'

-- Clipboard
opt.clipboard:append('unnamedplus')

-- Split Windows
opt.splitright = true
opt.splitbelow = true

-- Consider - as part of keyword
opt.iskeyword:append('-')

-- Mouse in all modes
opt.mouse = 'a'

-- Conceal
opt.conceallevel = 2

-- Folding: Treesitter folds are set per window in lua/plugins/treesitter.lua
opt.foldlevel = 20

-- Guides
opt.colorcolumn = '120,160'
opt.textwidth = 0

-- Spell
opt.spell = true
opt.spelllang = 'en_gb,en,cjk'
-- zg adds words to this repo's list. Left empty, Neovim writes them to
-- stdpath('data')/site/spell instead, outside git.
opt.spellfile = vim.fn.stdpath('config') .. '/spell/en.utf-8.add'
-- No "should start with a capital" marks: in config and code, the first word
-- after a blank line (a YAML key, say) isn't the start of a sentence.
opt.spellcapcheck = ''

-- Autoformat
vim.g.autoformat = true
