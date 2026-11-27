return {
  'stevearc/oil.nvim',
  lazy = false,
  keys = {
    {
      '-',
      desc = 'Oil',
      mode = { 'n', 'v' },
      '<cmd>Oil<cr>',
    },
  },
  opts = {
    columns = { 'icon', 'permissions', 'size', 'mtime' },
    skip_confirm_for_simple_edits = true,
    -- Keep hidden oil buffers so <BS> can return to them (they stay unlisted)
    cleanup_delay_ms = false,
    lsp_file_methods = { enabled = false },
    constrain_cursor = 'name',
    watch_for_changes = true,
    keymaps = {
      ['<ESC>'] = 'actions.close',
      -- Open the entry and record the jump on the tag stack, so <BS> comes back here
      ['<CR>'] = {
        desc = 'Open the entry under the cursor',
        mode = 'n',
        callback = function()
          local win = vim.api.nvim_get_current_win()
          local from = { vim.api.nvim_get_current_buf(), vim.fn.line('.'), vim.fn.col('.'), 0 }
          local entry = require('oil').get_cursor_entry()
          require('oil').select({}, function(err)
            if not err and entry and vim.api.nvim_win_is_valid(win) then
              vim.fn.settagstack(win, { items = { { tagname = entry.name, from = from } } }, 't')
            end
          end)
        end,
      },
      ['<C-q>'] = 'actions.send_to_qflist',
      ['<C-t>'] = { 'actions.select', opts = { tab = true, close = true } },
      ['~'] = 'actions.tcd',
      ['<Space>\\'] = function()
        require('core.mux').split(20, require('oil').get_current_dir())
      end,
      ['<Space>|'] = function()
        require('core.mux').split(40, require('oil').get_current_dir(), true)
      end,
      ['<Space><C-\\>'] = function()
        Snacks.terminal(nil, { cwd = require('oil').get_current_dir(), win = { position = 'float' } })
      end,
    },
    view_options = { show_hidden = true },
    float = { border = 'rounded' },
    confirmation = { border = 'rounded' },
    progress = { border = 'rounded' },
    ssh = { border = 'rounded' },
    keymaps_help = { border = 'rounded' },
  },
}
