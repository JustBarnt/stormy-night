-- Writes the terminal themes in extras/ from the palette. From the repo root: nvim -l scripts/extras.lua
local root = vim.fs.dirname(vim.fs.dirname(vim.fs.normalize(vim.fn.fnamemodify(_G.arg[0], ":p"))))
vim.opt.rtp:prepend(root)
local c = require("stormy-night.palette").get(require("stormy-night").defaults)
local path = root .. "/extras/ghostty/stormy-night"
vim.fn.writefile(require("stormy-night.extras.ghostty").generate(c), path)
io.stdout:write("wrote " .. path .. "\n")
