-- Writes the themes in extras/ from the palette. From the repo root: nvim -l scripts/extras.lua
local root = vim.fs.dirname(vim.fs.dirname(vim.fs.normalize(vim.fn.fnamemodify(_G.arg[0], ":p"))))
vim.opt.rtp:prepend(root)
local c = require("stormy-night.palette").get(require("stormy-night").defaults)

local function write(path, lines)
  vim.fn.mkdir(vim.fs.dirname(path), "p")
  vim.fn.writefile(lines, path)
  io.stdout:write("wrote " .. path .. "\n")
end

write(root .. "/extras/ghostty/stormy-night", require("stormy-night.extras.ghostty").generate(c))

local obsidian = require("stormy-night.extras.obsidian")
local dir = root .. "/extras/obsidian/" .. obsidian.name
write(dir .. "/manifest.json", obsidian.manifest())
write(dir .. "/theme.css", obsidian.css(c))
