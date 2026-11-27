-- Ansible YAML: a file under an Ansible folder (tasks/ and handlers/ only in a
-- project with ansible.cfg, since other tools use those names), or a playbook,
-- whose plays are top-level list items with `hosts:` or `import_playbook:`
local ansible_dirs = { roles = true, playbooks = true, plays = true, ['play.d'] = true, group_vars = true, host_vars = true }
local project_dirs = { tasks = true, handlers = true }

local function yaml_ft(path, bufnr)
  for _, dir in ipairs(vim.split(vim.fs.dirname(path), '/', { trimempty = true })) do
    if ansible_dirs[dir] or (project_dirs[dir] and vim.fs.root(path, 'ansible.cfg')) then
      return 'yaml.ansible'
    end
  end
  for _, line in ipairs(vim.api.nvim_buf_get_lines(bufnr, 0, 50, false)) do
    if line:match('^%- hosts:') or line:match('^  hosts:') or line:match('^%- [%w.]*import_playbook:') then
      return 'yaml.ansible'
    end
  end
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
    ['.*/docker%-compose[%w.-]*%.ya?ml'] = 'yaml.docker-compose',
    ['.*/compose[%w.-]*%.ya?ml'] = 'yaml.docker-compose',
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
vim.g.neovide_opacity = 0.9
