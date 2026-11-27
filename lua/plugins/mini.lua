-- mini.diff source for jj repos: the reference text is the file in @-, so
-- hunks are the working-copy change, also in repos git doesn't see. Refreshed
-- on entering, writing and refocusing the buffer, since @- moves with jj
-- commands. jj has no staging, so there is no apply_hunks: gh errors here.
local function jj_source()
  local function group(buf_id)
    return 'minidiff_jj_' .. buf_id
  end

  local function refresh(buf_id, root, rel)
    vim.system({
      'jj',
      '--ignore-working-copy',
      '--no-pager',
      '-R',
      root,
      'file',
      'show',
      '-r',
      '@-',
      'root-file:' .. vim.json.encode(rel),
    }, { text = true }, function(res)
      vim.schedule(function()
        if not vim.api.nvim_buf_is_valid(buf_id) then
          return
        end
        if res.code == 0 then
          MiniDiff.set_ref_text(buf_id, res.stdout)
        elseif (res.stderr or ''):find('No such path', 1, true) then
          -- New since @-: diff against one empty line, so the whole file shows
          -- (line 1 as changed, the rest as added). {} would hide all hunks.
          MiniDiff.set_ref_text(buf_id, '')
        else
          MiniDiff.fail_attach(buf_id)
        end
      end)
    end)
  end

  local function attach(buf_id)
    local path = vim.api.nvim_buf_get_name(buf_id)
    if path == '' or vim.fn.executable('jj') == 0 then
      return false
    end
    local root = vim.fs.root(path, '.jj')
    local rel = root and vim.fs.relpath(root, path)
    if not rel then
      return false
    end
    vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWritePost', 'FocusGained' }, {
      group = vim.api.nvim_create_augroup(group(buf_id), { clear = true }),
      buffer = buf_id,
      callback = function()
        refresh(buf_id, root, rel)
      end,
    })
    refresh(buf_id, root, rel)
  end

  local function detach(buf_id)
    pcall(vim.api.nvim_del_augroup_by_name, group(buf_id))
  end

  return { name = 'jj', attach = attach, detach = detach }
end

return {
  'nvim-mini/mini.nvim',
  lazy = false,

  config = function()
    -- an/in are Neovim's node selection (Treesitter, else LSP), not mini.ai's next
    require('mini.ai').setup({ mappings = { around_next = '', inside_next = '' } })
    require('mini.align').setup({})
    require('mini.move').setup({
      mappings = {
        up = 'K',
        down = 'J',
        left = 'H',
        right = 'L',
        line_up = '',
        line_down = '',
        line_left = '',
        line_right = '',
      },

      options = {
        reindent_linewise = true,
      },
    })
    -- gx opens URLs (Neovim's default) and gr* are Neovim's LSP keys, so
    -- replace lives on cr; no visual cr, which would make visual c wait
    require('mini.operators').setup({ exchange = { prefix = '' }, replace = { prefix = '' } })
    require('mini.operators').make_mappings('replace', { textobject = 'cr', line = 'crr', selection = '' })
    require('mini.pairs').setup({})
    require('mini.splitjoin').setup({})
    require('mini.surround').setup({})

    -- Neovim owns [b [q [l [d [t, mini.diff [j, and [c stays diff navigation
    require('mini.bracketed').setup({
      buffer = { suffix = '' },
      comment = { suffix = '' },
      diagnostic = { suffix = '' },
      jump = { suffix = '' },
      location = { suffix = '' },
      quickfix = { suffix = '' },
      treesitter = { suffix = '' },
    })
    -- jj first, so jj repos (colocated or not) diff against @-; git otherwise
    -- ]j [j ]J [J: changes since @- in jj repos, hunks against the index in git
    require('mini.diff').setup({
      source = { jj_source(), require('mini.diff').gen_source.git() },
      mappings = { goto_first = '[J', goto_prev = '[j', goto_next = ']j', goto_last = ']J' },
    })
    require('mini.git').setup({})
    require('mini.jump2d').setup({
      view = {
        dim = true,
        n_steps_ahead = 0,
      },
      mappings = {
        start_jumping = '\\',
      },
    })

    require('mini.icons').setup({})
    require('mini.statusline').setup({})
    require('mini.tabline').setup({})
    -- mini.tabline forces showtabline=2; start hidden, toggle with <leader>ub
    vim.o.showtabline = 0
  end,
}
