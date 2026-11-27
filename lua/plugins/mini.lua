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
  'echasnovski/mini.nvim',
  lazy = false,

  config = function()
    require('mini.ai').setup({})
    require('mini.align').setup({})
    require('mini.comment').setup({})
    -- require('mini.completion').setup({})
    -- require('mini.keymap').setup({})
    require('mini.move').setup({
      mappings = {
        up = 'K',
        down = 'J',
        left = 'H',
        right = 'L',
        line_up = 'K',
        line_down = 'J',
        line_left = 'H',
        line_right = 'L',
      },

      options = {
        reindent_linewise = true,
      },
    })
    -- gx opens the URL under the cursor (Neovim's default), not exchange
    require('mini.operators').setup({ exchange = { prefix = '' } })
    require('mini.pairs').setup({})
    require('mini.snippets').setup({})
    require('mini.splitjoin').setup({})
    require('mini.surround').setup({})

    -- require('mini.basics').setup({})
    require('mini.bracketed').setup({})
    -- require('mini.bufremove').setup({})
    require('mini.clue').setup({})
    -- require('mini.cmdline').setup({})
    -- require('mini.deps').setup({})
    -- jj first, so jj repos (colocated or not) diff against @-; git otherwise
    require('mini.diff').setup({
      source = { jj_source(), require('mini.diff').gen_source.git() },
    })
    require('mini.extra').setup({})
    require('mini.files').setup({})
    require('mini.git').setup({})
    require('mini.input').setup({})
    require('mini.jump').setup({})
    require('mini.jump2d').setup({
      view = {
        dim = true,
        n_steps_ahead = 0,
      },
      mappings = {
        start_jumping = 's',
      },
    })
    require('mini.misc').setup({})
    require('mini.pick').setup({})
    require('mini.sessions').setup({})
    require('mini.visits').setup({})

    -- require('mini.animate').setup({})
    -- require('mini.base16').setup({})
    require('mini.colors').setup({})
    -- require('mini.cursorword').setup({}) -- snacks.words already highlights the word under the cursor
    require('mini.hipatterns').setup({})
    -- require('mini.hues').setup({
    --     background = '#ff0000',
    --     foreground = '#00ff00',
    -- })
    require('mini.icons').setup({})
    -- require('mini.indentscope').setup({
    --   draw = {
    --     animation = require('mini.indentscope').gen_animation.none(),
    --   },
    -- })
    require('mini.map').setup({})
    require('mini.notify').setup({
      lsp_progress = {
        enable = false,
        level = 'INFO',
      },
      window = {
        config = function()
          local has_statusline = vim.o.laststatus > 0
          local pad = vim.o.cmdheight + (has_statusline and 1 or 0)

          return {
            anchor = 'SE',
            col = vim.o.columns,
            row = vim.o.lines - pad,
          }
        end,
      },
    })
    -- require('mini.starter').setup({})
    require('mini.statusline').setup({})
    require('mini.tabline').setup({})
    -- mini.tabline forces showtabline=2; start hidden, toggle with <leader>ub
    vim.o.showtabline = 0
    -- require('mini.trailspace').setup({
    --   only_in_normal_buffers = true,
    -- })
  end,
}
