-- The colour scheme follows tinty (`tinty apply <scheme>` in dotfiles): the
-- scheme name in tinty's current_scheme file picks a native colourscheme from
-- `native` below, or else tinted-nvim's build of the same scheme. Running
-- nvims switch within a moment of `tinty apply`.

local default_scheme = 'base24-tokyo-night-dark'

-- tinty scheme -> native colourscheme, for schemes with a richer plugin.
local native = {
  ['base16-tokyo-night-dark'] = 'tokyonight-night',
  ['base24-tokyo-night-dark'] = 'tokyonight-night',
  ['base16-tokyo-night-storm'] = 'tokyonight-storm',
  ['base24-tokyo-night-storm'] = 'tokyonight-storm',
  ['base16-tokyo-night-moon'] = 'tokyonight-moon',
  ['base24-tokyo-night-moon'] = 'tokyonight-moon',
  ['base16-tokyo-night-light'] = 'tokyonight-day',
  ['base24-tokyo-night-light'] = 'tokyonight-day',
  ['base16-kanagawa'] = 'kanagawa-wave',
  ['base16-kanagawa-dragon'] = 'kanagawa-dragon',
  ['base24-kanagawa-dragon'] = 'kanagawa-dragon',
}

local current_scheme_file = vim.fs.joinpath(vim.env.XDG_DATA_HOME or vim.fn.expand('~/.local/share'), 'tinted-theming/tinty/current_scheme')

-- The scheme tinty last applied, or the default if tinty never ran.
local function read_scheme()
  local ok, lines = pcall(vim.fn.readfile, current_scheme_file)
  local name = ok and lines[1] and vim.trim(lines[1]) or ''
  return name ~= '' and name or default_scheme
end

local function apply(name)
  local ok, err
  if native[name] then
    ok, err = pcall(vim.cmd.colorscheme, native[name])
  else
    ok, err = pcall(require('tinted-nvim').load, name)
  end
  if not ok then
    vim.notify(('colorscheme: cannot load %s: %s'):format(name, err), vim.log.levels.WARN)
    if name ~= default_scheme then
      apply(default_scheme)
    end
  end
end

-- Mix two 0xRRGGBB colours: t of the way from a to b.
local function blend(a, b, t)
  local out = 0
  for _, shift in ipairs({ 16, 8, 0 }) do
    local x, y = bit.band(bit.rshift(a, shift), 255), bit.band(bit.rshift(b, shift), 255)
    out = out + bit.lshift(math.floor(x + (y - x) * t + 0.5), shift)
  end
  return out
end

-- Many schemes give the selection nearly the cursor line's colour (or, in
-- tinted-nvim's builds, one darker than the background), so a one-line `V`
-- looked like nothing happened. Tint the cursor line towards the scheme's
-- Function colour instead, which stays visible against both.
local function visible_selection()
  local function get(name)
    return vim.api.nvim_get_hl(0, { name = name, link = false })
  end
  local base = get('CursorLine').bg or get('Normal').bg
  local accent = get('Function').fg
  if base and accent then
    vim.api.nvim_set_hl(0, 'Visual', { bg = blend(base, accent, 0.3) })
  end
end

-- Apply the current scheme, then reapply whenever tinty changes it. Watches
-- the folder, not the file, so a file replaced by rename is still seen.
local function follow_tinty()
  vim.api.nvim_create_autocmd('ColorScheme', { callback = visible_selection })
  local applied = read_scheme()
  apply(applied)

  local dir = vim.fs.dirname(current_scheme_file)
  local watcher = vim.uv.new_fs_event()
  if not watcher or vim.fn.isdirectory(dir) == 0 then
    return
  end
  watcher:start(
    dir,
    {},
    vim.schedule_wrap(function(err, fname)
      if err or (fname and fname ~= 'current_scheme') then
        return
      end
      local name = read_scheme()
      if name ~= applied then
        applied = name
        apply(name)
      end
    end)
  )
end

return {
  {
    'tinted-theming/tinted-nvim',
    lazy = false,
    priority = 1000,
    config = function()
      -- Selection is follow_tinty's job, so the native map can come first.
      require('tinted-nvim').setup({
        default_scheme = default_scheme,
        apply_scheme_on_startup = false,
        selector = { enabled = false },
      })
      follow_tinty()
    end,
  },
  {
    'folke/tokyonight.nvim',
    lazy = true,
    opts = {},
  },
  {
    'rebelot/kanagawa.nvim',
    lazy = true,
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
    end,
  },
}
