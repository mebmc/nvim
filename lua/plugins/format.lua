return {
  'stevearc/conform.nvim',
  lazy = false,
  opts = {
    format_on_save = function(bufnr)
      -- :FormatDisable turns this off globally, :FormatDisable! for one buffer
      if vim.g.autoformat and vim.b[bufnr].autoformat ~= false then
        return { timeout_ms = 1500, lsp_format = 'fallback' }
      end
    end,

    formatters_by_ft = {
      fish = { 'fish_indent' },
      go = { 'goimports' },
      javascript = { 'biome' },
      lua = { 'stylua' },
      python = { 'ruff_format' },
      sh = { 'shfmt' },
      terraform = { 'terraform_fmt' },
      typescript = { 'biome' },
      yaml = { 'yamlfmt' },
    },

    formatters = {
      shfmt = {
        prepend_args = function(self, ctx)
          return { '-i', '4' }
        end,
      },
    },
  },
}
