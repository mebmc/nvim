return {
  'rebelot/kanagawa.nvim',
  lazy = false,
  priority = 1000,
  opts = {
    background = {
      dark = 'wave',
    },
    -- Darken inactive splits so the focused one stands out
    dimInactive = true,
    commentStyle = { italic = true },
    keywordStyle = { bold = true, italic = false },
    colors = {
      -- Theme roles (applied on top of the palette below)
      theme = {
        all = {
          ui = {
            bg_gutter = 'none', -- line numbers blend into the editor
            bg_visual = '#2D4F67', -- selection: clearly visible (1.9:1 vs bg)
            bg_search = '#5C4A1E', -- search: amber, distinct from selection
          },
          syn = {
            parameter = '#D5A4A6', -- warm, so params stand apart from violet keywords
            punct = '#8A8F98', -- quiet grey brackets and commas
          },
        },
      },
      palette = {
        -- Background colors (darkest to lightest)
        sumiInk0 = '#0A0A0A',
        sumiInk1 = '#0E0E0E', -- inactive splits (dimInactive)
        sumiInk2 = '#111111',
        sumiInk3 = '#141414', -- editor background
        sumiInk4 = '#202020', -- floats, colorcolumn
        sumiInk5 = '#2A2A2A', -- cursor line, split borders
        sumiInk6 = '#4E4E4E', -- float borders, non-text

        -- Popup and Floats
        waveBlue1 = '#322C47',
        waveBlue2 = '#4c4464',

        -- Diff and Git
        winterGreen = '#2B3328',
        winterYellow = '#49443C',
        winterRed = '#43242B',
        winterBlue = '#252535',
        autumnGreen = '#76A56A',
        autumnRed = '#C34043',
        autumnYellow = '#DCA561',

        -- Diag
        samuraiRed = '#E82424',
        roninYellow = '#FF9E3B',
        waveAqua1 = '#7E9CD8',
        dragonBlue = '#7FB4CA',

        -- Foreground and Comments
        oldWhite = '#C8C093',
        fujiWhite = '#E6DCC0', -- softer than #F9E7C0 to reduce glare (12:1)
        fujiGray = '#8E8D84', -- comments: 4.9:1, up from 3.4:1
        oniViolet = '#BFA3E6',
        oniViolet2 = '#BCACDB',
        crystalBlue = '#8CABFF',
        springViolet1 = '#938AA9',
        springViolet2 = '#9CABCA',
        springBlue = '#7FC4EF',
        waveAqua2 = '#77BBDD',

        springGreen = '#98BB6C',
        boatYellow1 = '#938056',
        boatYellow2 = '#C0A36E',
        carpYellow = '#FFEE99',

        sakuraPink = '#D27E99',
        waveRed = '#E46876',
        peachRed = '#FF5D62',
        surimiOrange = '#FFAA44',
        katanaGray = '#717C7C',
      },
    },
    -- Highlight overrides live here so they survive :colorscheme reloads
    overrides = function(colors)
      local p = colors.palette
      return {
        -- Quiet hints instead of error red
        LspInlayHint = { fg = '#6E7280', bg = 'NONE', italic = true },
        CopilotGhostText = { fg = '#4B8A5A', italic = true },
        -- Find your place: bright current line number, quiet others
        LineNr = { fg = '#5E5E5E' },
        CursorLineNr = { fg = p.carpYellow, bold = true },
        -- Diffs tint the background only, so syntax colours stay readable
        DiffAdd = { bg = '#25331F' },
        DiffDelete = { fg = '#7A3438', bg = '#3A1F22' },
        DiffChange = { bg = '#262636' },
        DiffText = { bg = '#3B3B5A', bold = true },
        -- Spelling: wavy underline, text untouched
        SpellBad = { undercurl = true, sp = p.peachRed },
        SpellCap = { undercurl = true, sp = p.roninYellow },
        -- Floats one step lighter than the editor, with a subtle border
        NormalFloat = { fg = p.fujiWhite, bg = p.sumiInk4 },
        FloatBorder = { fg = p.sumiInk6, bg = p.sumiInk4 },
        FloatTitle = { fg = p.crystalBlue, bg = p.sumiInk4, bold = true },
        WinSeparator = { fg = p.sumiInk5 },
        -- Current search match stands out from the other matches
        CurSearch = { fg = p.sumiInk3, bg = p.roninYellow, bold = true },
        IncSearch = { fg = p.sumiInk3, bg = p.roninYellow, bold = true },
        -- Diagnostic messages on a faint tint of their colour
        DiagnosticVirtualTextError = { fg = p.peachRed, bg = '#372020' },
        DiagnosticVirtualTextWarn = { fg = p.roninYellow, bg = '#3A2E22' },
        DiagnosticVirtualTextInfo = { fg = p.dragonBlue, bg = '#2B3134' },
        DiagnosticVirtualTextHint = { fg = p.waveAqua1, bg = '#2A2E35' },
        -- Markdown: one bold colour per heading level
        ['@markup.heading.1.markdown'] = { fg = p.surimiOrange, bold = true },
        ['@markup.heading.2.markdown'] = { fg = p.carpYellow, bold = true },
        ['@markup.heading.3.markdown'] = { fg = p.springGreen, bold = true },
        ['@markup.heading.4.markdown'] = { fg = p.springBlue, bold = true },
        ['@markup.heading.5.markdown'] = { fg = p.oniViolet, bold = true },
        ['@markup.heading.6.markdown'] = { fg = p.sakuraPink, bold = true },
      }
    end,
  },
  config = function(_, opts)
    require('kanagawa').setup(opts)
    vim.cmd('colorscheme kanagawa')
  end,
}
