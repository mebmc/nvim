-- Run headless at image build time: install Mason packages and treesitter
-- parsers, then exit non-zero if anything is missing.
local timeout = 30 * 60 * 1000

local function fail(msg)
  io.stderr:write(msg .. '\n')
  vim.cmd('cquit 1')
end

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
  fail('mason registry refresh timed out')
end

local packages = vim.deepcopy(extra_packages)
local lspconfig_to_package = require('mason-lspconfig').get_mappings().lspconfig_to_package
for _, server in ipairs(require('mason-lspconfig.settings').current.ensure_installed) do
  table.insert(packages, lspconfig_to_package[server] or server)
end

for _, name in ipairs(packages) do
  local pkg = registry.get_package(name)
  if not pkg:is_installed() and not pkg:is_installing() then
    pkg:install()
  end
end

local function missing()
  return vim.tbl_filter(function(name)
    return not registry.get_package(name):is_installed()
  end, packages)
end

vim.wait(timeout, function()
  return #missing() == 0
end, 1000)

if #missing() > 0 then
  fail('mason packages not installed: ' .. table.concat(missing(), ', '))
end

-- nvim-treesitter (main branch) ignores ensure_installed, so read it from the spec
require('lazy').load({ plugins = { 'nvim-treesitter' } })
local plugin = require('lazy.core.config').plugins['nvim-treesitter']
local opts = require('lazy.core.plugin').values(plugin, 'opts', false)
require('nvim-treesitter').install(opts.ensure_installed, { summary = true }):wait(timeout)

vim.cmd('qa')
