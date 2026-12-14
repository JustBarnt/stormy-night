-- A Visual Studio 2026 theme from the palette, written straight as a .pkgdef: one [$RootKey$\Themes\{theme}\<category>]
-- section per category, its colors in a binary "Data" blob. The blob layout follows Microsoft's own writer
-- (microsoft/theme-converter, ColorCompiler/*Record.cs), all little-endian:
--   i32 total size (this field included), i32 version 11, i32 category count, then per category
--   16-byte GUID, i32 item count, then per item
--   i32 name length, UTF-8 name, u8 background type [+ 4 color bytes], u8 foreground type [+ 4 color bytes]
-- A color carries its 4 bytes (R, G, B, A) only for the types that have data: raw, color index, system, automatic.
local M = {}

M.name = "Stormy Night"
M.id = "{ee71a271-6f97-4ce2-98f9-99118c945c1f}"
-- Visual Studio's Dark theme. Stormy Night falls back to it for every item it doesn't set, as VS 2026's own accent
-- themes do.
M.dark = "{1ded0138-47ce-435e-84ef-9ec1f439b749}"

M.version = 11
M.type = { invalid = 0, raw = 1, colorindex = 2, syscolor = 3, vscolor = 4, automatic = 5 }
local has_data = { [1] = true, [2] = true, [3] = true, [5] = true }

---@class stormy-night.vs.Color
---@field type integer one of M.type
---@field rgba? integer[] {r, g, b, a}, 0-255; only for the types that carry data

---@class stormy-night.vs.Item
---@field name string
---@field bg? stormy-night.vs.Color
---@field fg? stormy-night.vs.Color

---@class stormy-night.vs.Category
---@field guid string "{xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx}", lower case
---@field items stormy-night.vs.Item[]

--- A raw color from "#rrggbb" or "#rrggbbaa".
---@param hex string
---@return stormy-night.vs.Color
function M.raw(hex)
  local a = #hex == 9 and tonumber(hex:sub(8, 9), 16) or 255
  return {
    type = M.type.raw,
    rgba = { tonumber(hex:sub(2, 3), 16), tonumber(hex:sub(4, 5), 16), tonumber(hex:sub(6, 7), 16), a },
  }
end

local function i32(n)
  return string.char(n % 256, math.floor(n / 256) % 256, math.floor(n / 65536) % 256, math.floor(n / 16777216) % 256)
end

local function read_i32(b, i)
  local b1, b2, b3, b4 = b:byte(i, i + 3)
  return b1 + b2 * 256 + b3 * 65536 + b4 * 16777216
end

-- A GUID's bytes as .NET's Guid.ToByteArray gives them: the first three groups little-endian, the rest as written.
local function guid_bytes(guid)
  local h = guid:gsub("[{}%-]", "")
  assert(#h == 32, "not a GUID: " .. guid)
  local order = { 7, 5, 3, 1, 11, 9, 15, 13, 17, 19, 21, 23, 25, 27, 29, 31 }
  local out = {}
  for _, i in ipairs(order) do
    out[#out + 1] = string.char(tonumber(h:sub(i, i + 1), 16))
  end
  return table.concat(out)
end

local function read_guid(b, i)
  local x = function(j)
    return ("%02x"):format(b:byte(i + j))
  end
  return ("{%s%s%s%s-%s%s-%s%s-%s%s-%s%s%s%s%s%s}"):format(
    x(3),
    x(2),
    x(1),
    x(0),
    x(5),
    x(4),
    x(7),
    x(6),
    x(8),
    x(9),
    x(10),
    x(11),
    x(12),
    x(13),
    x(14),
    x(15)
  )
end

local function color_bytes(c)
  c = c or { type = M.type.invalid }
  if not has_data[c.type] then
    return string.char(c.type)
  end
  return string.char(c.type, unpack(c.rgba))
end

--- The binary "Data" value for one or more categories.
---@param categories stormy-night.vs.Category[]
---@return string
function M.encode(categories)
  local body = { i32(M.version), i32(#categories) }
  for _, cat in ipairs(categories) do
    body[#body + 1] = guid_bytes(cat.guid)
    body[#body + 1] = i32(#cat.items)
    for _, item in ipairs(cat.items) do
      body[#body + 1] = i32(#item.name) .. item.name .. color_bytes(item.bg) .. color_bytes(item.fg)
    end
  end
  local s = table.concat(body)
  return i32(#s + 4) .. s
end

--- The categories in a "Data" value. Errors when the bytes don't follow the layout or the size field is wrong.
---@param b string
---@return stormy-night.vs.Category[]
function M.decode(b)
  assert(read_i32(b, 1) == #b, ("size field %d, blob %d bytes"):format(read_i32(b, 1), #b))
  assert(read_i32(b, 5) == M.version, "version " .. read_i32(b, 5))
  local i, cats = 13, {}
  local function color()
    local t = b:byte(i)
    i = i + 1
    if not has_data[t] then
      return t ~= 0 and { type = t } or nil
    end
    local c = { type = t, rgba = { b:byte(i, i + 3) } }
    i = i + 4
    return c
  end
  for _ = 1, read_i32(b, 9) do
    local cat = { guid = read_guid(b, i), items = {} }
    i = i + 16
    local n = read_i32(b, i)
    i = i + 4
    for _ = 1, n do
      local len = read_i32(b, i)
      local item = { name = b:sub(i + 4, i + 3 + len) }
      i = i + 4 + len
      item.bg = color()
      item.fg = color()
      cat.items[#cat.items + 1] = item
    end
    cats[#cats + 1] = cat
  end
  assert(i == #b + 1, ("%d bytes left over"):format(#b + 1 - i))
  return cats
end

--- A blob as a .pkgdef hex value, the way VS writes it: one line, lower-case bytes separated by commas.
---@param b string
---@return string
function M.hex(b)
  return "hex:" .. (b:gsub(".", function(ch)
    return ("%02x,"):format(ch:byte())
  end):sub(1, -2))
end

--- The bytes of a .pkgdef hex value ("hex:4c,05,..." or just the bytes).
---@param s string
---@return string
function M.unhex(s)
  local out = {}
  for x in s:gsub("^hex:", ""):gmatch("%x%x") do
    out[#out + 1] = string.char(tonumber(x, 16))
  end
  return table.concat(out)
end

--- The .pkgdef lines: the theme root, then one section per category. The caller writes them with a UTF-8 BOM and
--- CRLF line endings, as VS's own .pkgdef files are.
---@param sections { name: string, categories: stormy-night.vs.Category[] }[] section name = VS's category name
---@return string[]
function M.pkgdef(sections)
  local root = ("[$RootKey$\\Themes\\%s]"):format(M.id)
  local lines = {
    root,
    ('@="%s"'):format(M.name),
    ('"Name"="%s"'):format(M.name),
    ('"FallbackId"="%s"'):format(M.dark),
  }
  for _, s in ipairs(sections) do
    lines[#lines + 1] = ""
    lines[#lines + 1] = ("[$RootKey$\\Themes\\%s\\%s]"):format(M.id, s.name)
    lines[#lines + 1] = '"Data"=' .. M.hex(M.encode(s.categories))
  end
  return lines
end

-- The editor's color categories, by the names VS gives them. The C++, C# and editor-surface items all live in the
-- MEF category; Dark splits them over several sections, but a section is only a registry key.
M.category = {
  ["Text Editor MEF Items"] = "{75a05685-00a8-4ded-bae5-e7a50bfa929a}",
  ["Text Editor Language Service Items"] = "{e0187991-b458-4f7e-8ca9-42c9a573b56c}",
  ["Text Editor Text Manager Items"] = "{58e96763-1d3b-4e05-b6ba-ff7115fd0b7b}",
  ["Text Editor Text Marker Items"] = "{ff349800-ea43-46c1-8c98-878e78f46501}",
  Shell = "{73708ded-2d56-4aad-b8eb-73b20d3f4bff}",
  ShellInternal = "{5af241b7-5627-4d12-bfb1-2b67d11127d7}",
}
local section_order = {
  "Text Editor Text Manager Items",
  "Text Editor Language Service Items",
  "Text Editor MEF Items",
  "Text Editor Text Marker Items",
  "Shell",
  "ShellInternal",
}

-- "Use the default" for the half of an item a color doesn't set, as Dark writes it.
local auto = { type = M.type.automatic, rgba = { 0, 0, 0, 0 } }

--- The editor's items, mapped from the Neovim theme's groups (see the plan doc's color mapping). Each name goes in
--- every category Dark defines it in; names Dark leaves at their defaults (Roslyn's field name and others) go in MEF.
---@param c stormy-night.Colors
---@return { name: string, categories: stormy-night.vs.Category[] }[]
function M.sections(c)
  local blend = function(color, alpha, base)
    return require("stormy-night.util").blend(color, alpha, base or c.bg)
  end
  local items = {}
  for name in pairs(M.category) do
    items[name] = {}
  end
  local function put(cats, name, bg, fg)
    for _, cat in ipairs(cats) do
      table.insert(items[cat], { name = name, bg = bg and M.raw(bg) or auto, fg = fg and M.raw(fg) or auto })
    end
  end
  local MEF, LS, TM, MARK =
    "Text Editor MEF Items",
    "Text Editor Language Service Items",
    "Text Editor Text Manager Items",
    "Text Editor Text Marker Items"
  -- Code colors set the foreground only.
  local function fg(cats, color, names)
    for _, name in ipairs(names) do
      put(cats, name, nil, color)
    end
  end

  -- Base kinds, shared by every language. Both categories carry them in Dark.
  fg({ MEF, LS }, c.fg, { "Identifier" })
  fg({ LS }, c.fg, { "Text" })
  fg({ MEF, LS }, c.purple, { "Keyword" })
  fg({ MEF, LS }, c.comment, { "Comment" })
  fg({ MEF, LS }, c.green, { "String" })
  fg({ MEF, LS }, c.orange, { "Number" })
  fg({ MEF, LS }, c.blue5, { "Operator" })
  fg({ MEF, LS }, c.cyan, { "Preprocessor Keyword" })
  fg({ MEF, LS }, c.dark5, { "Excluded Code" })
  fg({ LS }, c.green, { "String(C# @ Verbatim)" })
  fg({ LS }, c.type, { "User Types", "User Types(Value types)", "User Types(Delegates)", "User Types(Enums)" })
  fg({ LS }, c.type, { "User Types(Type parameters)" })
  fg({ LS }, blend(c.type, 0.7, c.fg), { "User Types(Interfaces)" })
  fg({ LS }, c.comment, { "XML Comment" })

  -- C++ (IntelliSense semantic colorization).
  fg({ MEF }, c.magenta, { "CppControlKeywordSyntacticTokenFormat", "CppStringEscapeCharacterSyntacticTokenFormat" })
  fg({ MEF }, c.purple, { "CppNewDeleteSemanticTokenFormat" })
  fg({ MEF }, c.red, { "CppParameterSemanticTokenFormat" })
  fg({ MEF }, c.fg, { "CppLocalVariableSemanticTokenFormat", "CppGlobalVariableSemanticTokenFormat" })
  fg({ MEF }, c.green1, {
    "CppMemberFieldSemanticTokenFormat",
    "CppStaticMemberFieldSemanticTokenFormat",
    "CppPropertySemanticTokenFormat",
    "CppEventSemanticTokenFormat",
  })
  fg({ MEF }, c.blue, {
    "CppFunctionSemanticTokenFormat",
    "CppMemberFunctionSemanticTokenFormat",
    "CppStaticMemberFunctionSemanticTokenFormat",
    "CppFunctionTemplateSemanticTokenFormat",
  })
  fg({ MEF }, c.type, {
    "CppTypeSemanticTokenFormat",
    "CppRefTypeSemanticTokenFormat",
    "CppValueTypeSemanticTokenFormat",
    "CppClassTemplateSemanticTokenFormat",
    "CppGenericTypeSemanticTokenFormat",
  })
  fg({ MEF }, c.cyan, {
    "CppMacroSemanticTokenFormat",
    "CppNamespaceSemanticTokenFormat",
    "CppAttributesSyntacticTokenFormat",
  })
  fg({ MEF }, c.orange, { "CppEnumSemanticTokenFormat", "CppUDLNumberSemanticTokenFormat" })
  fg({ MEF }, c.green, { "CppUDLStringSemanticTokenFormat", "CppStringDelimiterCharacterSyntacticTokenFormat" })
  fg({ MEF }, c.blue5, { "CppOperatorSemanticTokenFormat", "CppMemberOperatorSemanticTokenFormat" })
  fg({ MEF }, c.dark3, { "CppInlineHintsFormat" })

  -- C# (Roslyn classifications; names from Roslyn's ClassificationTypeNames.cs).
  fg({ MEF }, c.magenta, { "keyword - control", "string - escape character", "regex - other escape" })
  fg({ MEF }, c.red, { "parameter name" })
  fg({ MEF }, c.fg, { "local name" })
  fg({ MEF }, c.fg_dark, { "punctuation" })
  fg({ MEF }, c.blue5, { "operator - overloaded" })
  fg({ MEF }, c.blue, { "method name", "extension method name" })
  fg({ MEF }, c.green1, { "field name", "property name", "event name" })
  fg({ MEF }, c.orange, { "enum member name", "constant name" })
  fg({ MEF }, c.cyan, { "namespace name" })
  fg({ MEF }, c.type, {
    "class name",
    "record class name",
    "struct name",
    "record struct name",
    "delegate name",
    "enum name",
    "module name",
    "type parameter name",
  })
  fg({ MEF }, blend(c.type, 0.7, c.fg), { "interface name" })
  fg({ MEF }, c.green, { "string - verbatim", "regex - text", "regex - self escaped character" })
  fg({ MEF }, c.cyan, { "regex - character class", "regex - grouping" })
  fg({ MEF }, c.blue5, { "regex - anchor", "regex - quantifier", "regex - alternation" })
  fg({ MEF }, c.comment, {
    "regex - comment",
    "xml doc comment - comment",
    "xml doc comment - delimiter",
    "xml doc comment - name",
    "xml doc comment - text",
    "xml doc comment - attribute name",
    "xml doc comment - attribute quotes",
    "xml doc comment - attribute value",
    "xml doc comment - entity reference",
    "xml doc comment - processing instruction",
    "xml doc comment - cdata section",
  })
  fg({ MEF }, c.dark3, { "inline hints" })

  -- The editor surface.
  put({ TM }, "Plain Text", c.bg, c.fg)
  put({ TM }, "Indicator Margin", c.bg, nil)
  put({ TM, MEF }, "Selected Text", c.bg_visual, nil)
  put({ TM, MEF }, "Inactive Selected Text", blend(c.bg_visual, 0.5), nil)
  put({ TM, MEF }, "Visible Whitespace", nil, c.fg_gutter)
  fg({ MEF }, c.fg_gutter, { "Line Number", "outlining.verticalrule" })
  fg({ MEF }, c.orange, { "Selected Line Number" })
  put({ MEF }, "CurrentLineActiveFormat", c.bg_highlight, c.bg_highlight)
  put({ MEF }, "brace matching", c.fg_gutter, nil)
  put({ MARK }, "Brace Matching (Rectangle)", c.fg_gutter, nil)
  -- Neovim has no rainbow brackets: every level is plain punctuation.
  fg({ MEF }, c.fg_dark, { "brace pair level one", "brace pair level two", "brace pair level three" })
  fg({ MEF }, c.error, { "mismatched brace" })
  put({ MEF }, "MarkerFormatDefinition/HighlightedReference", c.fg_gutter, c.fg)
  put({ MEF }, "MarkerFormatDefinition/HighlightedWrittenReference", c.fg_gutter, c.fg)
  put({ MEF }, "MarkerFormatDefinition/HighlightedDefinition", c.fg_gutter, c.fg)
  put({ MEF }, "MarkerFormatDefinition/FindHighlight", c.bg_search, c.fg)
  -- Squiggles draw in the foreground.
  fg({ MEF, MARK }, c.error, { "syntax error", "compiler error" })
  fg({ MEF, MARK }, c.magenta, { "other error" })
  fg({ MEF, MARK }, c.warning, { "compiler warning" })
  fg({ MEF, MARK }, c.hint, { "hinted suggestion" })
  put({ MEF, MARK }, "Track Changes before save", c.git.change, nil)
  put({ MEF, MARK }, "Track Changes after save", c.git.add, nil)
  put({ MARK }, "Bookmark", c.blue0, nil)
  -- Debugging, as Neovim's DapStoppedLine and breakpoint signs.
  put({ MEF }, "Current Statement", blend(c.warning, 0.25), c.fg)
  put({ MEF }, "Breakpoint (Enabled)", blend(c.error, 0.3), c.fg)

  -- The UI: VS 2026 draws it from the Fluent fills in Shell and ShellInternal. Dark's steps, darkest to lightest,
  -- become the Neovim theme's backgrounds; the accent is TabLineSel's blue. The rest falls back to Dark.
  local function fill(cat, list)
    for name, color in pairs(list) do
      -- A fill has no foreground: encode writes a missing color as "none".
      table.insert(items[cat], { name = name, bg = M.raw(color) })
    end
  end
  local function alpha(color, a)
    return color .. ("%02x"):format(a)
  end
  local accent = c.blue
  local accent_text = blend(c.blue, 0.5, c.fg)
  fill("Shell", {
    SolidBackgroundFillBaseAlt = c.black,
    SolidBackgroundFillSecondary = c.bg_dark1,
    SolidBackgroundFillBase = c.bg_dark,
    SolidBackgroundFillTertiary = c.bg,
    SolidBackgroundFillQuaternary = c.bg_highlight,
    SolidBackgroundFillQuinary = c.bg_float,
    SolidBackgroundFillSenary = blend(c.fg_gutter, 0.5, c.bg_float),
    SurfaceBackgroundFillDefault = c.bg_float,
    AccentFillDefault = accent,
    AccentFillSecondary = alpha(accent, 0xe5),
    AccentFillTertiary = alpha(accent, 0xcc),
    AccentFillSenary = alpha(accent, 0x1f),
    AccentFillAlt = accent_text,
    AccentTextFillPrimary = accent_text,
    AccentTextFillSecondary = accent_text,
    AccentTextFillTertiary = accent,
    AccentFillSelectedTextBackground = c.blue0,
    AccentFillSelectedTextBackgroundSubtle = alpha(c.blue0, 0x66),
    TextFillPrimary = c.fg,
    TextFillSecondary = c.fg_dark,
    TextFillTertiary = c.dark5,
    TextFillDisabled = c.dark3,
    TextOnAccentFillPrimary = c.black,
    HyperlinkFillPrimary = c.cyan,
    HyperlinkFillSecondary = c.blue,
    HyperlinkFillTertiary = alpha(c.blue, 0xe6),
    SystemFillAttention = c.info,
    SystemFillCaution = c.warning,
    SystemFillCautionBackground = blend(c.warning, 0.15, c.bg_dark),
    SystemFillCritical = c.red,
    SystemFillCriticalBackground = blend(c.error, 0.2, c.bg_dark),
    SystemFillSuccess = c.green,
    SystemFillSuccessBackground = blend(c.green, 0.15, c.bg_dark),
    ControlSolidFillDefault = c.fg_gutter,
    CardStrokeDefaultSolid = c.bg_dark1,
  })
  fill("ShellInternal", {
    EnvironmentBackground = c.bg_dark1,
    EnvironmentBody = c.bg_dark1,
    EnvironmentBodyText = c.fg,
    EnvironmentHeader = c.bg_dark,
    EnvironmentHeaderInactive = c.bg_dark,
    EnvironmentTab = c.bg_dark,
    EnvironmentTabInactive = c.bg_dark,
    EnvironmentBorder = accent,
    EnvironmentBorderInactive = c.fg_gutter,
    EnvironmentIndicator = alpha(accent, 0x60),
    EnvironmentLogo = accent,
    CaptionControlCloseFillPrimary = c.red1,
    CaptionControlCloseFillSecondary = alpha(c.red1, 0xe6),
    StatusBarBackgroundFillBuilding = blend(c.purple, 0.35, c.bg_dark),
    StatusBarBackgroundFillDebugging = blend(c.orange, 0.35, c.bg_dark),
    StatusBarBackgroundFillSolutionLoading = blend(c.blue0, 0.6, c.bg_dark),
  })
  -- pairs() has no order; sort so the generated file only changes when a color does.
  for _, cat in ipairs { "Shell", "ShellInternal" } do
    table.sort(items[cat], function(x, y)
      return x.name < y.name
    end)
  end

  local out = {}
  for _, name in ipairs(section_order) do
    out[#out + 1] = { name = name, categories = { { guid = M.category[name], items = items[name] } } }
  end
  return out
end

return M
