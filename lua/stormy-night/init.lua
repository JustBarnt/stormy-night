---@class stormy-night.Config
---@field transparent? boolean no background in the editor, so the terminal's shows through
---@field styles? { comments?: vim.api.keyset.highlight, keywords?: vim.api.keyset.highlight, functions?: vim.api.keyset.highlight, variables?: vim.api.keyset.highlight }
---@field terminal_colors? boolean set the 16 colors of :terminal buffers
---@field on_colors? fun(colors: stormy-night.Colors) change the palette before the groups are made
---@field on_highlights? fun(highlights: table<string, vim.api.keyset.highlight|string>, colors: stormy-night.Colors)

local M = {}

---@type stormy-night.Config
M.defaults = {
  transparent = false,
  styles = {
    comments = {},
    keywords = { italic = true },
    functions = { bold = true },
    variables = {},
  },
  terminal_colors = true,
}

---@type stormy-night.Config
M.options = vim.deepcopy(M.defaults)

---@param opts? stormy-night.Config
function M.setup(opts)
  M.options = vim.tbl_deep_extend("force", vim.deepcopy(M.defaults), opts or {})
end

---@param c stormy-night.Colors
local function terminal(c)
  -- stylua: ignore
  local colors = {
    c.black, c.red, c.green, c.yellow, c.blue, c.magenta, c.cyan, c.fg_dark,
    c.terminal_black, c.red, c.green, c.yellow, c.blue, c.magenta, c.cyan, c.fg,
  }
  for i, color in ipairs(colors) do
    vim.g["terminal_color_" .. (i - 1)] = color
  end
end

--- Loads the colorscheme; `:colorscheme stormy-night` calls this.
function M.load()
  if vim.g.colors_name then
    vim.cmd("hi clear")
  end
  vim.o.background = "dark"
  vim.g.colors_name = "stormy-night"

  local opts = M.options
  local c = require("stormy-night.palette").get(opts)
  local groups = {}
  for _, name in ipairs { "editor", "syntax", "plugins" } do
    for group, spec in pairs(require("stormy-night.groups." .. name).get(c, opts)) do
      groups[group] = spec
    end
  end
  if opts.on_highlights then
    opts.on_highlights(groups, c)
  end

  local set_hl = vim.api.nvim_set_hl
  for group, spec in pairs(groups) do
    set_hl(0, group, type(spec) == "string" and { link = spec } or spec)
  end
  if opts.terminal_colors then
    terminal(c)
  end
end

--- The palette with its derived colors, for statuslines and other code that wants the theme's colors.
---@return stormy-night.Colors
function M.colors()
  return require("stormy-night.palette").get(M.options)
end

return M
