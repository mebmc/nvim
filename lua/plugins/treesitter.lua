-- nvim-treesitter's main branch only installs parsers and queries. Neovim
-- does the rest: this file starts highlighting, indent and folds per buffer,
-- installs missing parsers, and maps the textobject and selection keys.
-- Parser installs need the tree-sitter CLI (pinned in dotfiles' mise config)
-- and a C compiler.

-- Parsers installed at startup; any other parser installs the first time a
-- file of its language opens. Passed as opts.ensure_installed, which
-- docker/bootstrap.lua also reads to build them into the image.
local ensure_installed = {
  'awk',
  'bash',
  'c',
  'cmake',
  'comment',
  'cpp',
  'css',
  'devicetree',
  'diff',
  'disassembly',
  'dockerfile',
  'git_config',
  'git_rebase',
  'gitattributes',
  'gitignore',
  'go',
  'gomod',
  'gosum',
  'gpg',
  'graphql',
  'hcl',
  'html',
  'http',
  'javascript',
  'jq',
  'jsdoc',
  'json',
  'json5',
  'jsonnet',
  'kdl',
  'llvm',
  'lua',
  'luadoc',
  'make',
  'markdown',
  'markdown_inline',
  'mermaid',
  'nix',
  'objdump',
  'passwd',
  'php',
  'phpdoc',
  'promql',
  'python',
  'query',
  're2c',
  'regex',
  'requirements',
  'rst',
  'rust',
  'scheme',
  'scss',
  'solidity',
  'sql',
  'ssh_config',
  'strace',
  'templ',
  'terraform',
  'todotxt',
  'toml',
  'tsx',
  'typescript',
  'udev',
  'vim',
  'vimdoc',
  'xml',
  'yaml',
  'zig',
}

-- Highlighting, indent and folds for one buffer; false if the parser won't load
local function attach(buf, lang)
  if not pcall(vim.treesitter.start, buf, lang) then
    return false
  end
  if vim.treesitter.query.get(lang, 'indents') then
    vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end
  for _, win in ipairs(vim.fn.win_findbuf(buf)) do
    vim.wo[win][0].foldmethod = 'expr'
    vim.wo[win][0].foldexpr = 'v:lua.vim.treesitter.foldexpr()'
  end
  return true
end

local function parser_loads(lang)
  local ok, added = pcall(vim.treesitter.language.add, lang)
  return ok and added == true
end

local install_tried = {}

local function on_filetype(args)
  local lang = vim.treesitter.language.get_lang(args.match)
  if not lang then
    return
  end
  if parser_loads(lang) then
    attach(args.buf, lang)
    return
  end
  -- Not installed: install once per session if nvim-treesitter knows it
  local ts = require('nvim-treesitter')
  if install_tried[lang] or not vim.list_contains(ts.get_available(), lang) then
    return
  end
  install_tried[lang] = true
  ts.install({ lang }):await(vim.schedule_wrap(function()
    if not parser_loads(lang) then
      vim.notify_once(
        ('Treesitter: installing the %s parser failed; see :TSLog and :checkhealth nvim-treesitter'):format(lang),
        vim.log.levels.WARN
      )
      return
    end
    if vim.api.nvim_buf_is_valid(args.buf) then
      attach(args.buf, lang)
    end
  end))
end

local function textobject_keys()
  local select = require('nvim-treesitter-textobjects.select')
  local move = require('nvim-treesitter-textobjects.move')
  local swap = require('nvim-treesitter-textobjects.swap')
  local map = vim.keymap.set

  for key, query in pairs({
    aa = '@parameter.outer',
    ia = '@parameter.inner',
    af = '@function.outer',
    ['if'] = '@function.inner',
    ac = '@class.outer',
    ic = '@class.inner',
  }) do
    map({ 'x', 'o' }, key, function()
      select.select_textobject(query, 'textobjects')
    end, { desc = 'select ' .. query })
  end

  for key, spec in pairs({
    [']m'] = { move.goto_next_start, '@function.outer' },
    [']]'] = { move.goto_next_start, '@class.outer' },
    [']M'] = { move.goto_next_end, '@function.outer' },
    [']['] = { move.goto_next_end, '@class.outer' },
    ['[m'] = { move.goto_previous_start, '@function.outer' },
    ['[['] = { move.goto_previous_start, '@class.outer' },
    ['[M'] = { move.goto_previous_end, '@function.outer' },
    ['[]'] = { move.goto_previous_end, '@class.outer' },
  }) do
    map({ 'n', 'x', 'o' }, key, function()
      spec[1](spec[2], 'textobjects')
    end, { desc = 'move to ' .. spec[2] })
  end

  map('n', '<leader>a', function()
    swap.swap_next('@parameter.inner')
  end, { desc = 'swap with next parameter' })
  map('n', '<leader>A', function()
    swap.swap_previous('@parameter.inner')
  end, { desc = 'swap with previous parameter' })
end

-- Incremental selection with Neovim's built-in node selection (v_an / v_in)
local function selection_keys()
  local function select(target)
    return function()
      pcall(vim.treesitter.select, target, vim.v.count1)
    end
  end
  vim.keymap.set({ 'n', 'x' }, '<c-space>', select('parent'), { desc = 'select/grow treesitter node' })
  vim.keymap.set('x', '<M-space>', select('child'), { desc = 'shrink treesitter selection' })
end

return {
  'nvim-treesitter/nvim-treesitter',
  -- The main branch doesn't support lazy-loading: its queries must be on the
  -- runtimepath before the first file's FileType event
  lazy = false,
  dependencies = {
    'nvim-treesitter/nvim-treesitter-textobjects',
  },
  build = ':TSUpdate',
  init = function()
    -- Stop Neovim's filetype plugins (python, rust, ...) overriding ]m, [[
    -- and the other textobject keys in their buffers
    vim.g.no_plugin_maps = true
  end,
  opts = { ensure_installed = ensure_installed },
  config = function(_, opts)
    require('nvim-treesitter').setup({})
    require('nvim-treesitter').install(opts.ensure_installed)

    require('nvim-treesitter-textobjects').setup({
      select = { lookahead = true }, -- jump forward to the textobject, like targets.vim
      move = { set_jumps = true },
    })
    textobject_keys()
    selection_keys()

    vim.treesitter.language.register('terraform', { 'opentofu', 'opentofu-vars' })
    vim.api.nvim_create_autocmd('FileType', {
      group = vim.api.nvim_create_augroup('treesitter_attach', { clear = true }),
      callback = on_filetype,
    })
  end,
}
