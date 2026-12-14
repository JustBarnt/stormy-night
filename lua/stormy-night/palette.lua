-- The colors: a muted gray-purple background, grays at the same hue, and the syntax hues on top.
local Util = require("stormy-night.util")

---@class stormy-night.Palette
local base = {
  -- Backgrounds, darkest to lightest: OKLCH hue 295, chroma 0.018.
  bg_dark1 = "#1f1e26",
  bg_dark = "#211f28", -- statusline
  bg = "#282630",
  bg_highlight = "#2f2e38", -- cursor line
  bg_float = "#312f39", -- floats and popups: a shade lighter, so they read as on top

  -- Grays: Storm's lightness at the background's hue.
  fg_gutter = "#44405b",
  terminal_black = "#4a4661",
  dark3 = "#5d5a76",
  dark5 = "#7c7996",
  comment = "#68729d", -- Storm's #565f89 hue, lighter: 3.2:1 instead of 2.4:1

  fg = "#c0caf5",
  fg_dark = "#a9b1d6",

  -- Storm's syntax colors.
  blue = "#7aa2f7",
  blue0 = "#3d59a1",
  blue1 = "#2ac3de",
  blue2 = "#0db9d7",
  blue5 = "#89ddff",
  blue6 = "#b4f9f8",
  blue7 = "#394b70",
  cyan = "#7dcfff",
  green = "#9ece6a",
  green1 = "#73daca",
  green2 = "#41a6b5",
  magenta = "#bb9af7",
  magenta2 = "#ff007c",
  orange = "#ff9e64",
  purple = "#9d7cd8",
  red = "#f7768e",
  red1 = "#db4b4b",
  teal = "#1abc9c",
  yellow = "#e0af68",
}

local M = {}

--- The palette with its derived colors. `on_colors` may change any of them first.
---@param opts stormy-night.Config
---@return stormy-night.Colors
function M.get(opts)
  ---@class stormy-night.Colors: stormy-night.Palette
  local c = vim.deepcopy(base)
  c.none = "NONE"

  -- Types are yellow: Storm's blue1 types got lost among the blue and purple tokens. Parameters, which were that
  -- yellow, take Storm's red (also its `this`, which is rare).
  c.type = c.yellow
  c.parameter = c.red

  c.black = Util.blend(c.bg, 0.8, "#000000")
  c.border = c.black
  c.border_highlight = Util.blend(c.blue1, 0.8, c.bg)

  c.bg_popup = c.bg_float
  c.bg_statusline = c.bg_dark
  c.bg_sidebar = c.bg
  c.bg_visual = Util.blend(c.blue0, 0.4, c.bg)
  c.bg_search = c.blue0
  c.fg_sidebar = c.fg_dark
  c.fg_float = c.fg

  c.error = c.red1
  c.warning = c.yellow
  c.info = c.blue2
  c.hint = c.teal
  c.todo = c.blue

  c.git = { add = "#449dab", change = "#6183bb", delete = "#914c54", ignore = c.dark3 }
  c.diff = {
    add = Util.blend(c.green2, 0.25, c.bg),
    delete = Util.blend(c.red1, 0.25, c.bg),
    -- 0.4 keeps changed lines visible against bg
    change = Util.blend(c.blue7, 0.4, c.bg),
    text = c.blue7,
  }

  c.rainbow = { c.blue, c.yellow, c.green, c.teal, c.magenta, c.purple, c.orange, c.red }

  -- The 16 ANSI colors, for :terminal and the Ghostty theme. 9-14 are brighter than 1-6 so bold and bright text stand
  -- out in a terminal. 8 is dark5, not terminal_black: shells draw hints in it, and those need to stay readable.
  -- stylua: ignore
  c.terminal = {
    c.black,          c.red,     c.green,   c.yellow,  c.blue,    c.magenta, c.cyan,    c.fg_dark,
    c.dark5,          "#ff899d", "#9fe044", "#faba4a", "#8db0ff", "#c7a9ff", "#a4daff", c.fg,
  }

  if opts.on_colors then
    opts.on_colors(c)
  end
  return c
end

return M
