local keys = {
  {
    '<leader><enter>',
    desc = 'harpoon list',
    mode = { 'n', 'v' },
    function()
      local harpoon = require('harpoon')
      harpoon.ui:toggle_quick_menu(harpoon:list())
    end,
  },
  {
    '<leader>=',
    desc = 'harpoon add',
    mode = { 'n', 'v' },
    function()
      require('harpoon'):list():add()
    end,
  },
}
for i = 1, 7 do
  table.insert(keys, {
    '<leader>' .. i,
    desc = 'harpoon ' .. i,
    mode = { 'n', 'v' },
    function()
      require('harpoon'):list():select(i)
    end,
  })
end

return {
  'ThePrimeagen/harpoon',
  branch = 'harpoon2',
  lazy = false,
  dependencies = { 'nvim-lua/plenary.nvim' },
  keys = keys,
  opts = {
    menu = {
      width = 120,
    },
  },
}
