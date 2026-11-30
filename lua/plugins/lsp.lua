return {
  {
    'folke/lazydev.nvim',
    ft = 'lua',
    opts = {
      library = {
        { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
        { path = 'snacks.nvim', words = { 'Snacks' } },
        { path = 'mini.nvim', words = { 'Mini%u' } },
      },
    },
  },
  {
    'mason-org/mason.nvim',
    lazy = false,
    -- Tools that aren't LSP servers: conform's formatters, and shellcheck for
    -- bashls. Installed at startup here, and by docker/bootstrap.lua in the image.
    opts = { ensure_installed = { 'biome', 'shellcheck', 'shfmt', 'stylua', 'yamlfmt' } },
    config = function(_, opts)
      local tools = opts.ensure_installed
      require('mason').setup(vim.tbl_extend('force', opts, { ensure_installed = nil }))
      if #vim.api.nvim_list_uis() == 0 then
        return
      end
      local registry = require('mason-registry')
      registry.refresh(function()
        for _, name in ipairs(tools) do
          local pkg = registry.get_package(name)
          if not pkg:is_installed() and not pkg:is_installing() then
            pkg:install()
          end
        end
      end)
    end,
  },
  {
    'neovim/nvim-lspconfig',
    lazy = false,
    dependencies = {
      'mason-org/mason-lspconfig.nvim',
      'saghen/blink.cmp',
      'b0o/schemastore.nvim',
    },
    config = function()
      local servers = {
        'ansiblels',
        'basedpyright',
        'bashls',
        'docker_language_server',
        'fish_lsp',
        'jsonls',
        'just',
        'lua_ls',
        'marksman',
        'ruff',
        'taplo',
        'terraformls',
        'tofu_ls',
        'ts_ls',
        'yamlls',
      }
      -- Mason builds these from source, so only ask for them where the tools
      -- they build with are; nil's build also runs nix
      local needs = { gopls = { 'go' }, gitlab_ci_ls = { 'cargo' }, nil_ls = { 'cargo', 'nix' } }
      for server, tools in pairs(needs) do
        if vim.iter(tools):all(function(t)
          return vim.fn.executable(t) == 1
        end) then
          table.insert(servers, server)
        end
      end

      vim.lsp.config('ansiblels', {
        settings = {
          ansible = {
            ansible = {
              path = 'ansible',
              collectionsPath = 'ansible_collections',
              enable = true,
            },
            python = {
              interpreterPath = 'python3',
            },
            lint = {
              enabled = true,
              path = 'ansible-lint',
              showRule = true,
            },
          },
        },
      })

      -- ruff lints and organizes imports; basedpyright types and hovers
      vim.lsp.config('basedpyright', {
        settings = { basedpyright = { disableOrganizeImports = true } },
      })
      vim.lsp.config('ruff', {
        on_attach = function(client)
          client.server_capabilities.hoverProvider = false
        end,
      })

      vim.lsp.config('bashls', {
        filetypes = { 'sh', 'zsh' },
        settings = {
          bashIde = {
            globPattern = '*@(.sh|.inc|.bash|.command|.zsh)',
          },
        },
      })

      vim.lsp.config('jsonls', {
        settings = {
          json = {
            schemas = require('schemastore').json.schemas(),
            validate = { enable = true },
          },
        },
      })

      vim.lsp.config('lua_ls', {
        settings = {
          Lua = {
            runtime = { version = 'LuaJIT' },
            workspace = { checkThirdParty = false },
          },
        },
      })

      vim.lsp.config('marksman', {
        root_markers = { '.marksman.toml', '.jj', '.git' },
        -- .NET needs libicu unless told to skip it, and slim images lack it
        cmd_env = { DOTNET_SYSTEM_GLOBALIZATION_INVARIANT = '1' },
      })

      vim.lsp.config('ts_ls', {
        root_markers = { 'package.json', '.git', '.jj' },
      })

      vim.lsp.config('yamlls', {
        settings = {
          yaml = {
            customTags = {
              '!Ref',
              '!ImportValue',
              '!reference',
              '!reference sequence',
            },
            format = { enable = false },
            schemaStore = { enable = false, url = '' },
            schemas = require('schemastore').yaml.schemas(),
            keyOrdering = false,
          },
        },
      })

      local function executable(cmd)
        local path = vim.fn.exepath(cmd)
        return path ~= '' and path or nil
      end

      vim.lsp.config('terraformls', {
        init_options = {
          terraform = { path = executable('wrapped-terraform') },
        },
      })

      vim.lsp.config('tofu_ls', {
        init_options = {
          opentofu = { path = executable('wrapped-opentofu') },
        },
        filetypes = { 'opentofu', 'opentofu-vars' },
      })

      require('mason-lspconfig').setup({
        ensure_installed = servers,
        automatic_enable = servers,
      })
    end,
  },
}
