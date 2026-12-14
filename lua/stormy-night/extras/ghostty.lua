-- A Ghostty theme file from the palette. Rex reads the same format through its "Import Theme" command.
local M = {}

---@param c stormy-night.Colors
---@return string[]
function M.generate(c)
  local lines = {}
  for i, color in ipairs(c.terminal) do
    lines[#lines + 1] = ("palette = %d=%s"):format(i - 1, color)
  end
  vim.list_extend(lines, {
    "background = " .. c.bg,
    "foreground = " .. c.fg,
    "cursor-color = " .. c.fg,
    "cursor-text = " .. c.bg,
    "selection-background = " .. c.bg_visual,
    "selection-foreground = " .. c.fg,
  })
  return lines
end

return M
