# stormy-night

A dark Neovim colorscheme: Tokyo Night Storm's syntax colors on a muted gray-purple background.

- **Calmer background.** Storm's vivid blue-violet `#24283b` becomes `#282630`: the same lightness with half the
  tint. The grays (line numbers, borders, whitespace) follow it, at Storm's contrast.
- **Storm's syntax colors, at their exact values,** with one change: types are yellow (`#e0af68`), so they stand out
  from the blue and purple of functions, keywords and namespaces. Parameters, which were yellow, are rose (`#f7768e`).
- **Readable comments:** `#68729d`, 3.2:1 against the background (Storm's are 2.4:1).
- **Floats and popups a shade lighter** than the editor, so they read as on top.
- Italic keywords and bold functions by default.

## Install

With [lazy.nvim](https://github.com/folke/lazy.nvim):

```lua
{
  "JustBarnt/stormy-night",
  lazy = false,
  priority = 1000,
  config = function()
    vim.cmd.colorscheme("stormy-night")
  end,
}
```

## Options

Call `setup` before `:colorscheme` to change the defaults:

```lua
require("stormy-night").setup({
  transparent = false, -- no editor background, so the terminal's shows through
  styles = {
    comments = {},
    keywords = { italic = true },
    functions = { bold = true },
    variables = {},
  },
  terminal_colors = true, -- the 16 colors of :terminal buffers
  on_colors = function(colors) end, -- change the palette
  on_highlights = function(highlights, colors) end, -- change or add groups
})
```

`require("stormy-night").colors()` returns the palette, for statuslines and other code.

## Plugins

Themed: snacks.nvim, blink.cmp, blink.indent, which-key, bufferline, trouble, gitsigns, mini.diff, mini.icons,
neogit, flash, nvim-dap, grug-far, lazy.nvim, time-machine, obsidian.nvim. Plugins that link to the editor's groups
(diagnostics, diffs, floats) follow without entries of their own.

obsidian.nvim sets its own colors over the colorscheme's. To use the theme's, set `ui = { hl_groups = vim.NIL }` in its
options: it merges `ui` into its defaults, so `{}` would keep them.

## Ghostty and Rex

`extras/ghostty/stormy-night` is the same palette as a Ghostty theme.

- **Ghostty:** copy it to `~/.config/ghostty/themes/` and set `theme = stormy-night`, or give `theme` the file's full path.
- **Rex:** run **Import Theme** from the command palette and pick the file.

## Claude Code

`extras/claude-code/stormy-night.json` is a theme for the Claude Code CLI. Copy it to `~/.claude/themes/`, then run
`/theme` and pick **Stormy Night**. It leaves the terminal's background and ANSI colors to your terminal's theme.

## Obsidian

`extras/obsidian/Stormy Night/` is an Obsidian theme (dark only) with headings scaled a step above Minimal's: small steps, no
giant headings. Copy the folder into `<vault>/.obsidian/themes/`, keeping its name, then pick **Stormy Night** under
Settings → Appearance → Themes. Obsidian Sync carries it to other devices when **Themes and snippets** is on.

## Visual Studio

`extras/visualstudio/` builds a Visual Studio 2026 theme (dark only) that colors the editor like the Neovim theme and falls
back to Dark for the rest of the UI. Themes in Visual Studio set colors only, so there's no italic or bold.

1. Build it with `pwsh extras/visualstudio/build.ps1`. It writes
   `extras/visualstudio/bin/Release/net472/StormyNight.vsix`.
2. Close Visual Studio, then open the `.vsix` to install it.
3. Pick **Stormy Night** under Tools → Theme.

## Generated files

The theme files in `extras/` are generated: after a palette change, run `nvim -l scripts/extras.lua` from the repo root.
The Visual Studio project files beside `StormyNight.pkgdef` are written by hand.

## Credits

The syntax colors and most group assignments come from [tokyonight.nvim](https://github.com/folke/tokyonight.nvim)
by Folke Lemaitre, under the Apache License 2.0; see `NOTICE`. The Obsidian theme's heading scale follows
[Minimal](https://github.com/kepano/obsidian-minimal) by Steph Ango (MIT).

## License

Apache License 2.0; see `LICENSE`.
