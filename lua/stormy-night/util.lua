---@class stormy-night.util
local M = {}

---@param hex string
---@return integer, integer, integer
local function rgb(hex)
  return tonumber(hex:sub(2, 3), 16), tonumber(hex:sub(4, 5), 16), tonumber(hex:sub(6, 7), 16)
end

--- `fg` laid over `bg` at `alpha` (0 = all `bg`, 1 = all `fg`), as a hex color. How every derived color is made:
--- a tint of a palette color on the background reads as that color, but quieter.
---@param fg string
---@param alpha number
---@param bg string
---@return string
function M.blend(fg, alpha, bg)
  local fr, fg_, fb = rgb(fg)
  local br, bg_, bb = rgb(bg)
  local function mix(f, b)
    return math.floor(alpha * f + (1 - alpha) * b + 0.5)
  end
  return string.format("#%02x%02x%02x", mix(fr, br), mix(fg_, bg_), mix(fb, bb))
end

return M
