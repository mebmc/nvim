return {
  'chrisgrieser/nvim-recorder',
  opts = {
    slots = { 'x', 'z' },

    dynamicSlots = 'static',

    mapping = {
      startStopRecording = '<leader>mr',
      playMacro = 'U',
      switchSlot = '<leader>ms',
      editMacro = '<leader>me',
      deleteAllMacros = '<leader>md',
      yankMacro = '<leader>my',
      -- ⚠️ this should be a string you don't use in insert mode during a macro
      addBreakPoint = '##',
    },

    clear = false,
  },
  config = function(_, opts)
    require('recorder').setup(opts)
    vim.keymap.set('n', '<leader>mm', 'U', { remap = true, desc = 'Play Macro' })
  end,
}
