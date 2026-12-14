-- An Obsidian theme from the palette: manifest.json and theme.css, for <vault>/.obsidian/themes/Stormy Night/.
-- Obsidian requires the folder to be named exactly as the manifest's name.
local Util = require("stormy-night.util")

local M = {}

M.name = "Stormy Night"

---@param hex string
---@return number r, number g, number b
local function rgb(hex)
  return tonumber(hex:sub(2, 3), 16), tonumber(hex:sub(4, 5), 16), tonumber(hex:sub(6, 7), 16)
end

---@param hex string
---@return number h, number s, number l degrees and percentages
local function hsl(hex)
  local r, g, b = rgb(hex)
  r, g, b = r / 255, g / 255, b / 255
  local max, min = math.max(r, g, b), math.min(r, g, b)
  local l = (max + min) / 2
  if max == min then
    return 0, 0, l * 100
  end
  local d = max - min
  local s = l > 0.5 and d / (2 - max - min) or d / (max + min)
  local h = max == r and (g - b) / d + (g < b and 6 or 0) or max == g and (b - r) / d + 2 or (r - g) / d + 4
  return h * 60, s * 100, l * 100
end

-- Written by hand, not with vim.json.encode, to keep the keys in the order Obsidian's sample theme uses.
---@return string[]
function M.manifest()
  return {
    "{",
    ('  "name": "%s",'):format(M.name),
    '  "version": "1.0.0",',
    '  "minAppVersion": "1.10.6",',
    '  "author": "JustBarnt",',
    '  "authorUrl": "https://github.com/JustBarnt/stormy-night"',
    "}",
  }
end

---@param c stormy-night.Colors
---@return string[]
function M.css(c)
  local blend = function(color, alpha, base)
    return Util.blend(color, alpha, base or c.bg)
  end
  local h, s, l = hsl(c.blue)
  local lines = {
    "/* Stormy Night for Obsidian. Generated from the stormy-night palette by scripts/extras.lua; don't edit by hand. */",
    "",
    "/* Heading scale after Minimal by Steph Ango (MIT), a step larger: small steps, no giant headings. */",
    "body {",
  }
  local scale = {
    { "1.25em", 600, "normal" },
    { "1.15em", 600, "normal" },
    { "1.075em", 500, "normal" },
    { "1em", 500, "normal" },
    { "0.9em", 500, "small-caps" },
    { "0.85em", 400, "small-caps" },
  }
  for i, hd in ipairs(scale) do
    lines[#lines + 1] = ("  --h%d-size: %s;"):format(i, hd[1])
    lines[#lines + 1] = ("  --h%d-weight: %d;"):format(i, hd[2])
    lines[#lines + 1] = ("  --h%d-variant: %s;"):format(i, hd[3])
  end
  vim.list_extend(lines, {
    "  --inline-title-size: 1.25em;",
    "  --inline-title-weight: 600;",
    "}",
    "",
    ".theme-dark {",
  })

  -- The grays Obsidian builds on, from the background to the text in the theme's hue.
  local base = {
    ["00"] = 0,
    ["05"] = 0.03,
    ["10"] = 0.05,
    ["20"] = 0.08,
    ["25"] = 0.11,
    ["30"] = 0.14,
    ["35"] = 0.18,
    ["40"] = 0.25,
    ["50"] = 0.35,
    ["60"] = 0.55,
    ["70"] = 0.7,
    ["100"] = 1,
  }
  local keys = vim.tbl_keys(base)
  table.sort(keys, function(a, b)
    return tonumber(a) < tonumber(b)
  end)
  for _, k in ipairs(keys) do
    lines[#lines + 1] = ("  --color-base-%s: %s;"):format(k, blend(c.fg, base[k]))
  end

  -- Obsidian's named colors; callouts and many plugins take theirs from the -rgb forms.
  local named = {
    { "red", c.red },
    { "orange", c.orange },
    { "yellow", c.yellow },
    { "green", c.green },
    { "cyan", c.cyan },
    { "blue", c.blue },
    { "purple", c.magenta },
    { "pink", c.purple },
  }
  for _, n in ipairs(named) do
    local r, g, b = rgb(n[2])
    lines[#lines + 1] = ("  --color-%s: %s;"):format(n[1], n[2])
    lines[#lines + 1] = ("  --color-%s-rgb: %d, %d, %d;"):format(n[1], r, g, b)
  end

  local vars = {
    { "accent-h", ("%.0f"):format(h) },
    { "accent-s", ("%.0f%%"):format(s) },
    { "accent-l", ("%.0f%%"):format(l) },

    { "background-primary", c.bg },
    { "background-primary-alt", c.bg_highlight },
    { "background-secondary", c.bg_dark },
    { "background-secondary-alt", c.bg_dark1 },
    { "background-modifier-hover", c.bg_float },
    { "background-modifier-active-hover", blend(c.blue, 0.15) },
    { "background-modifier-border", c.fg_gutter },
    { "background-modifier-border-hover", c.dark3 },
    { "background-modifier-border-focus", c.blue },
    { "background-modifier-error", c.red1 },
    { "background-modifier-success", c.green1 },
    { "background-modifier-form-field", c.bg_dark1 },
    { "interactive-normal", c.bg_float },
    { "interactive-hover", c.fg_gutter },
    { "interactive-accent", c.blue },
    { "interactive-accent-hover", c.blue5 },

    { "text-normal", c.fg },
    { "text-muted", c.fg_dark },
    { "text-faint", c.comment },
    { "text-on-accent", c.black },
    { "text-on-accent-inverted", c.black },
    { "text-accent", c.blue },
    { "text-accent-hover", c.cyan },
    { "text-success", c.green1 },
    { "text-warning", c.warning },
    { "text-error", c.error },
    { "text-selection", c.bg_visual },
    { "text-highlight-bg", blend(c.yellow, 0.3) },
    { "caret-color", c.fg },

    -- Floats a shade lighter than the editor, as in Neovim.
    { "modal-background", c.bg_float },
    { "modal-border-color", c.border_highlight },
    { "prompt-border-color", c.border_highlight },

    { "heading-formatting", c.comment },
    { "inline-title-color", c.fg },
  }
  for i, color in ipairs { c.blue, c.yellow, c.green, c.teal, c.magenta, c.purple } do
    vars[#vars + 1] = { ("h%d-color"):format(i), color }
  end
  vim.list_extend(vars, {
    -- As obsidian.nvim draws them: wiki links magenta, tags blue5, open tasks blue and done ones green1.
    { "link-color", c.magenta },
    { "link-color-hover", c.purple },
    { "link-unresolved-color", c.magenta },
    { "link-unresolved-opacity", "0.6" },
    { "link-external-color", c.teal },
    { "link-external-color-hover", c.green1 },
    { "tag-color", c.blue5 },
    { "tag-color-hover", c.blue6 },
    { "tag-background", blend(c.blue5, 0.1) },
    { "tag-background-hover", blend(c.blue5, 0.2) },
    { "checkbox-border-color", c.blue },
    { "checkbox-border-color-hover", c.blue5 },
    { "checkbox-color", c.green1 },
    { "checkbox-color-hover", c.green },
    { "checkbox-marker-color", c.black },
    { "checklist-done-color", c.dark5 },
    { "blockquote-border-color", c.blue0 },

    -- Code as in Neovim, as far as Obsidian's fewer token kinds allow.
    { "code-background", c.bg_dark },
    { "code-normal", c.fg },
    { "code-comment", c.comment },
    { "code-function", c.blue },
    { "code-important", c.orange },
    { "code-keyword", c.magenta },
    { "code-operator", c.blue5 },
    { "code-property", c.green1 },
    { "code-punctuation", c.fg_dark },
    { "code-string", c.green },
    { "code-tag", c.red },
    { "code-value", c.orange },

    { "tab-container-background", c.bg_dark },
    { "tab-background-active", c.bg },
    { "tab-text-color", c.dark5 },
    { "tab-text-color-focused", c.fg_dark },
    { "tab-text-color-focused-active", c.fg },
    { "tab-text-color-focused-active-current", c.fg },
    { "tab-divider-color", c.fg_gutter },

    { "graph-text", c.fg },
    { "graph-line", c.fg_gutter },
    { "graph-node", c.fg_dark },
    { "graph-node-unresolved", c.dark3 },
    { "graph-node-focused", c.blue },
    { "graph-node-tag", c.blue5 },
    { "graph-node-attachment", c.yellow },
  })
  for _, v in ipairs(vars) do
    lines[#lines + 1] = ("  --%s: %s;"):format(v[1], v[2])
  end
  lines[#lines + 1] = "}"
  return lines
end

return M
