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

return M
