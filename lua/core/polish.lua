local function yaml_ft(path, bufnr)
  -- check if file is in roles, tasks, or handlers folder
  local path_regex = vim.regex '(tasks\\|roles\\|handlers\\|plays\\|play\\.d)/'
  if path_regex and path_regex:match_str(path) then
    return 'yaml.ansible'
  end

  -- return yaml if nothing else
  return 'yaml'
end

vim.filetype.add {
  extension = {
    hcl = 'hcl',
    tf = 'terraform',
    tfvars = 'terraform',
    tfstate = 'json',
    tofu = 'opentofu',
    tofuvars = 'opentofu-vars',
    yml = yaml_ft,
    yaml = yaml_ft,
    kdl = 'kdl',
  },
  filename = {
    ['.terraformrc'] = 'hcl',
    ['terraform.rc'] = 'hcl',
  },
  pattern = {
    ['.*%.gitlab%-ci%.ya?ml'] = 'yaml.gitlab',
    ['.*%.tfstate%.backup'] = 'json',
  },
}

vim.api.nvim_create_user_command('FormatDisable', function(args)
  if args.bang then
    -- FormatDisable! will disable formatting just for this buffer
    vim.b.autoformat = false
  else
    vim.g.autoformat = false
  end
end, {
  desc = 'Disable autoformat-on-save',
  bang = true,
})
vim.api.nvim_create_user_command('FormatEnable', function()
  vim.b.autoformat = true
  vim.g.autoformat = true
end, {
  desc = 'Re-enable autoformat-on-save',
})

-- Neovide settings
vim.g.neovide_transparency = 0.9

-- Update colours
local function set_indent_scope_hl()
  vim.api.nvim_set_hl(0, 'MiniIndentscopeSymbol', {
    fg = '#565f89',
    nocombine = true,
  })

  vim.api.nvim_set_hl(0, 'MiniIndentscopeSymbolOff', {
    fg = '#363f79',
    nocombine = true,
  })
end

set_indent_scope_hl()

vim.api.nvim_create_autocmd('ColorScheme', {
  callback = set_indent_scope_hl,
})
