-- Checks the Visual Studio encoder. From the repo root:
--   nvim -l tests/visualstudio.lua ["C:/Program Files/Microsoft Visual Studio/18/Community/Common7"]
-- With a VS folder, every theme blob VS ships is decoded and encoded again, and must come back byte for byte; that
-- is the proof the encoder writes what VS reads. Without one, that case is skipped.
local root = vim.fs.dirname(vim.fs.dirname(vim.fs.normalize(vim.fn.fnamemodify(_G.arg[0], ":p"))))
vim.opt.rtp:prepend(root)
local vs = require("stormy-night.extras.visualstudio")

local failed = 0
local function case(name, fn)
  local ok, err = pcall(fn)
  io.stdout:write(("%s  %s%s\n"):format(ok and "PASS" or "FAIL", name, ok and "" or ("\n      " .. tostring(err))))
  failed = failed + (ok and 0 or 1)
end

case("a GUID is written in .NET's byte order", function()
  -- The bytes VS's VCEditorColors.pkgdef has for the Text Editor MEF category.
  local blob = vs.encode { { guid = "{75a05685-00a8-4ded-bae5-e7a50bfa929a}", items = {} } }
  local want = "85,56,a0,75,a8,00,ed,4d,ba,e5,e7,a5,0b,fa,92,9a,00,00,00,00"
  assert(vs.hex(blob):sub(-#want) == want, vs.hex(blob))
end)

case("items come back as they went in", function()
  local cats = {
    {
      guid = "{75a05685-00a8-4ded-bae5-e7a50bfa929a}",
      items = {
        { name = "CppParameterSemanticTokenFormat", fg = vs.raw("#f7768e") },
        { name = "Selected Text", bg = vs.raw("#303a5d80"), fg = { type = vs.type.automatic, rgba = { 0, 0, 0, 0 } } },
        { name = "Plain Text", bg = vs.raw("#282630"), fg = vs.raw("#c0caf5") },
      },
    },
    { guid = "{e0187991-b458-4f7e-8ca9-42c9a573b56c}", items = { { name = "Keyword", fg = vs.raw("#9d7cd8") } } },
  }
  local blob = vs.encode(cats)
  assert(vim.deep_equal(vs.decode(blob), cats), vim.inspect(vs.decode(blob)))
  assert(vs.unhex(vs.hex(blob)) == blob)
end)

case("a wrong size field is refused", function()
  local blob = vs.encode { { guid = vs.dark, items = {} } }
  assert(not pcall(vs.decode, blob .. "\0"), "a trailing byte was accepted")
end)

case("the .pkgdef names the theme, falls back to Dark and holds each category", function()
  local cats =
    { { guid = "{e0187991-b458-4f7e-8ca9-42c9a573b56c}", items = { { name = "Comment", fg = vs.raw("#68729d") } } } }
  local lines = vs.pkgdef { { name = "Text Editor Language Service Items", categories = cats } }
  assert(lines[1] == ("[$RootKey$\\Themes\\%s]"):format(vs.id))
  assert(vim.tbl_contains(lines, ('"FallbackId"="%s"'):format(vs.dark)))
  assert(lines[6] == ("[$RootKey$\\Themes\\%s\\Text Editor Language Service Items]"):format(vs.id))
  assert(vim.deep_equal(vs.decode(vs.unhex(lines[7]:match('^"Data"=(.*)$'))), cats))
end)

local c = require("stormy-night.palette").get(require("stormy-night").defaults)

case("the generated .pkgdef decodes to the mapping", function()
  local path = root .. "/extras/visualstudio/StormyNight.pkgdef"
  local f = assert(io.open(path, "rb"))
  local text = f:read("*a")
  f:close()
  assert(text:sub(1, 3) == "\239\187\191", "no UTF-8 BOM")
  assert(not text:gsub("\r\n", ""):find("\n"), "a line ending that isn't CRLF")
  local want = vs.sections(c)
  local i = 0
  for name, hex in text:gmatch('\\Themes\\{[%x%-]+}\\([^%]]+)%]\r\n"Data"=(hex:[%x,]+)') do
    i = i + 1
    assert(want[i] and want[i].name == name, "section " .. i .. " is " .. name)
    assert(vim.deep_equal(vs.decode(vs.unhex(hex)), want[i].categories), name .. " differs from the mapping")
  end
  assert(i == #want, ("%d sections, the mapping has %d; run nvim -l scripts/extras.lua"):format(i, #want))
end)

case("no item is set twice in one category", function()
  for _, s in ipairs(vs.sections(c)) do
    local seen = {}
    for _, item in ipairs(s.categories[1].items) do
      assert(not seen[item.name], s.name .. ": " .. item.name .. " twice")
      seen[item.name] = true
    end
  end
end)

local common7 = _G.arg[1]
if common7 and vim.uv.fs_stat(common7) then
  -- Roslyn classifications no built-in theme sets, so VS's files don't name them; checked against Roslyn's
  -- ClassificationTypeNames.cs instead.
  local roslyn = {
    "field name",
    "property name",
    "event name",
    "enum member name",
    "constant name",
    "namespace name",
    "record class name",
    "record struct name",
    "string - escape character",
  }
  case("every item the theme sets exists in that category in VS", function()
    local known = {}
    for _, f in
      ipairs(vim.fs.find(function(name)
        return name:match("%.pkgdef$")
      end, { path = common7, type = "file", limit = math.huge }))
    do
      local text = table.concat(vim.fn.readfile(f), "\n")
      for hex in text:gmatch('%[%$RootKey%$\\Themes\\[^%]]+%]%s*\n"Data"=(hex:[%x,\\%s]+)') do
        for _, cat in ipairs(vs.decode(vs.unhex(hex))) do
          for _, item in ipairs(cat.items) do
            known[cat.guid .. "|" .. item.name] = true
          end
        end
      end
    end
    local missing = {}
    for _, s in ipairs(vs.sections(c)) do
      local cat = s.categories[1]
      for _, item in ipairs(cat.items) do
        local roslyn_only = cat.guid == vs.category["Text Editor MEF Items"] and vim.tbl_contains(roslyn, item.name)
        if not known[cat.guid .. "|" .. item.name] and not roslyn_only then
          missing[#missing + 1] = s.name .. ": " .. item.name
        end
      end
    end
    assert(#missing == 0, "not in VS:\n        " .. table.concat(missing, "\n        "))
  end)

  case("every theme blob VS ships round-trips byte for byte", function()
    local files = vim.fs.find(function(name)
      return name:match("%.pkgdef$")
    end, { path = common7, type = "file", limit = math.huge })
    local blobs, items = 0, 0
    for _, f in ipairs(files) do
      local text = table.concat(vim.fn.readfile(f), "\n")
      for section, hex in text:gmatch('%[(%$RootKey%$\\Themes\\[^%]]+)%]%s*\n"Data"=(hex:[%x,\\%s]+)') do
        local blob = vs.unhex(hex)
        local ok, cats = pcall(vs.decode, blob)
        assert(ok, section .. ": " .. tostring(cats))
        assert(vs.encode(cats) == blob, section .. ": encoded differently")
        blobs = blobs + 1
        for _, c in ipairs(cats) do
          items = items + #c.items
        end
      end
    end
    assert(blobs > 0, "no theme blobs under " .. common7)
    io.stdout:write(("      %d blobs, %d items from %d files\n"):format(blobs, items, #files))
  end)
else
  io.stdout:write("SKIP  every theme blob VS ships round-trips (no VS Common7 folder given)\n")
end

if failed > 0 then
  io.stdout:write(failed .. " failed\n")
  os.exit(1)
end
