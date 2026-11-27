-- Bootstrap lazy
local lazypath = vim.fn.stdpath('data') .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(lazypath) then
  local out = vim.fn.system({
    'git',
    'clone',
    '--filter=blob:none',
    'https://github.com/folke/lazy.nvim.git',
    '--branch=stable', -- latest stable release
    lazypath,
  })
  if vim.v.shell_error ~= 0 then
    error('cloning lazy.nvim failed:\n' .. out)
  end
end
vim.opt.rtp:prepend(lazypath)

-- This has to be set before initializing lazy
vim.g.mapleader = ' '

-- Initialize lazy with dynamic loading of anything in the plugins directory
require('lazy').setup('plugins', {
  rocks = { enabled = false }, -- no plugin here needs luarocks
  change_detection = {
    enabled = true, -- automatically check for config file changes and reload the ui
    notify = false, -- turn off notifications whenever plugin changes are made
  },
})

-- These modules are not loaded by lazy
require('core.options')
require('core.mappings')
require('core.autocmd')
require('core.polish')
