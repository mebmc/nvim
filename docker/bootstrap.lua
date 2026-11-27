-- Run with `nvim -u init.lua -l` at image build time: install Mason packages
-- and treesitter parsers, and exit non-zero if any of them fails.
local timeout = 30 * 60 * 1000

-- Formatters used by conform.nvim that are not LSP servers
local extra_packages = {
  'biome',
  'shfmt',
  'stylua',
  'yamlfmt',
}

local registry = require('mason-registry')

local refreshed = false
registry.refresh(function()
  refreshed = true
end)
if not vim.wait(timeout, function()
  return refreshed
end, 500) then
  error('mason registry refresh timed out', 0)
end

local packages = vim.deepcopy(extra_packages)
local lspconfig_to_package = require('mason-lspconfig').get_mappings().lspconfig_to_package
for _, server in ipairs(require('mason-lspconfig.settings').current.ensure_installed) do
  table.insert(packages, lspconfig_to_package[server] or server)
end

local failed = {}
registry:on('package:install:failed', function(pkg, result)
  failed[pkg.name] = tostring(result)
end)

for _, name in ipairs(packages) do
  local pkg = registry.get_package(name)
  if not pkg:is_installed() and not pkg:is_installing() then
    pkg:install()
  end
end

local function settled()
  for _, name in ipairs(packages) do
    if failed[name] then
      error('mason package ' .. name .. ' failed to install: ' .. failed[name], 0)
    end
    if not registry.get_package(name):is_installed() then
      return false
    end
  end
  return true
end

if not vim.wait(timeout, settled, 1000) then
  error('mason packages timed out', 0)
end

-- nvim-treesitter (main branch) ignores ensure_installed, so read it from the spec
require('lazy').load({ plugins = { 'nvim-treesitter' } })
local plugin = require('lazy.core.config').plugins['nvim-treesitter']
local opts = require('lazy.core.plugin').values(plugin, 'opts', false)
if not require('nvim-treesitter').install(opts.ensure_installed, { summary = true }):wait(timeout) then
  error('treesitter parsers failed to install', 0)
end
