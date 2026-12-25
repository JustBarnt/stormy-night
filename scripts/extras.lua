-- Writes the themes in extras/ from the palette. From the repo root: nvim -l scripts/extras.lua
local root = vim.fs.dirname(vim.fs.dirname(vim.fs.normalize(vim.fn.fnamemodify(_G.arg[0], ":p"))))
vim.opt.rtp:prepend(root)
local c = require("stormy-night.palette").get(require("stormy-night").defaults)

---@param opts? { bom?: boolean, crlf?: boolean }
local function write(path, lines, opts)
  opts = opts or {}
  vim.fn.mkdir(vim.fs.dirname(path), "p")
  local eol = opts.crlf and "\r\n" or "\n"
  local f = assert(io.open(path, "wb"))
  f:write((opts.bom and "\239\187\191" or "") .. table.concat(lines, eol) .. eol)
  f:close()
  io.stdout:write("wrote " .. path .. "\n")
end

write(root .. "/extras/ghostty/stormy-night", require("stormy-night.extras.ghostty").generate(c))
write(root .. "/extras/claude-code/stormy-night.json", require("stormy-night.extras.claude-code").generate(c))

local obsidian = require("stormy-night.extras.obsidian")
local dir = root .. "/extras/obsidian/" .. obsidian.name
write(dir .. "/manifest.json", obsidian.manifest())
write(dir .. "/theme.css", obsidian.css(c))

-- VS's own .pkgdef files are UTF-8 with a BOM and CRLF line endings.
local vs = require("stormy-night.extras.visualstudio")
write(root .. "/extras/visualstudio/StormyNight.pkgdef", vs.pkgdef(vs.sections(c)), { bom = true, crlf = true })
