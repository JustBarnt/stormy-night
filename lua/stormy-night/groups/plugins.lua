-- Plugin groups. Most plugins link their groups to the editor's (Diagnostic*, Diff*, NormalFloat), so only the
-- groups a plugin colors itself, or colors in a way that clashes, are here.
local Util = require("stormy-night.util")

local M = {}

---@param c stormy-night.Colors
---@param opts stormy-night.Config
---@return table<string, vim.api.keyset.highlight|string>
function M.get(c, opts)
  local blend = function(color, alpha)
    return Util.blend(color, alpha, c.bg)
  end
  local bg = opts.transparent and c.none or c.bg
  -- stylua: ignore
  local ret = {
    -- snacks.nvim
    SnacksNotifierDebug          = { fg = c.fg, bg = bg },
    SnacksNotifierBorderDebug    = { fg = blend(c.comment, 0.4), bg = bg },
    SnacksNotifierIconDebug      = { fg = c.comment },
    SnacksNotifierTitleDebug     = { fg = c.comment },
    SnacksNotifierError          = { fg = c.fg, bg = bg },
    SnacksNotifierBorderError    = { fg = blend(c.error, 0.4), bg = bg },
    SnacksNotifierIconError      = { fg = c.error },
    SnacksNotifierTitleError     = { fg = c.error },
    SnacksNotifierInfo           = { fg = c.fg, bg = bg },
    SnacksNotifierBorderInfo     = { fg = blend(c.info, 0.4), bg = bg },
    SnacksNotifierIconInfo       = { fg = c.info },
    SnacksNotifierTitleInfo      = { fg = c.info },
    SnacksNotifierTrace          = { fg = c.fg, bg = bg },
    SnacksNotifierBorderTrace    = { fg = blend(c.purple, 0.4), bg = bg },
    SnacksNotifierIconTrace      = { fg = c.purple },
    SnacksNotifierTitleTrace     = { fg = c.purple },
    SnacksNotifierWarn           = { fg = c.fg, bg = bg },
    SnacksNotifierBorderWarn     = { fg = blend(c.warning, 0.4), bg = bg },
    SnacksNotifierIconWarn       = { fg = c.warning },
    SnacksNotifierTitleWarn      = { fg = c.warning },
    SnacksDashboardDesc          = { fg = c.cyan },
    SnacksDashboardFooter        = { fg = c.blue1 },
    SnacksDashboardHeader        = { fg = c.blue },
    SnacksDashboardIcon          = { fg = c.blue1 },
    SnacksDashboardKey           = { fg = c.orange },
    SnacksDashboardSpecial       = { fg = c.purple },
    SnacksDashboardDir           = { fg = c.dark3 },
    SnacksProfilerIconInfo       = { fg = c.blue1, bg = blend(c.blue1, 0.3) },
    SnacksProfilerBadgeInfo      = { fg = c.blue1, bg = blend(c.blue1, 0.1) },
    SnacksProfilerIconTrace      = { fg = c.dark3, bg = blend(c.blue7, 0.3) },
    SnacksProfilerBadgeTrace     = { fg = c.dark3, bg = blend(c.blue7, 0.1) },
    SnacksFooterKey              = "SnacksProfilerIconInfo",
    SnacksFooterDesc             = "SnacksProfilerBadgeInfo",
    SnacksIndent                 = { fg = c.fg_gutter, nocombine = true },
    SnacksIndentScope            = { fg = c.blue1, nocombine = true },
    SnacksZenIcon                = { fg = c.purple },
    SnacksInputIcon              = { fg = c.blue1 },
    SnacksInputBorder            = { fg = c.yellow, bg = c.bg_float },
    SnacksInputTitle             = { fg = c.yellow, bg = c.bg_float },
    SnacksPickerInputBorder      = { fg = c.orange, bg = c.bg_float },
    SnacksPickerInputTitle       = { fg = c.orange, bg = c.bg_float },
    SnacksPickerBoxTitle         = { fg = c.orange, bg = c.bg_float },
    SnacksPickerSelected         = { fg = c.magenta2 },
    SnacksPickerToggle           = "SnacksProfilerBadgeInfo",
    SnacksPickerPickWinCurrent   = { fg = c.fg, bg = c.magenta2, bold = true },
    SnacksPickerPickWin          = { fg = c.fg, bg = c.bg_search, bold = true },
    SnacksDiffLabel              = { fg = c.blue1, bold = true },

    -- blink.cmp
    BlinkCmpMenu                 = { fg = c.fg, bg = c.bg_float },
    BlinkCmpMenuBorder           = { fg = c.border_highlight, bg = c.bg_float },
    BlinkCmpDoc                  = { fg = c.fg, bg = c.bg_float },
    BlinkCmpDocBorder            = { fg = c.border_highlight, bg = c.bg_float },
    BlinkCmpSignatureHelp        = { fg = c.fg, bg = c.bg_float },
    BlinkCmpSignatureHelpBorder  = { fg = c.border_highlight, bg = c.bg_float },
    BlinkCmpGhostText            = { fg = c.terminal_black },
    BlinkCmpLabel                = { fg = c.fg },
    BlinkCmpLabelDeprecated      = { fg = c.fg_gutter, strikethrough = true },
    BlinkCmpLabelMatch           = { fg = c.blue1 },
    BlinkCmpKindDefault          = { fg = c.fg_dark },

    -- blink.indent
    BlinkIndent                  = { fg = c.fg_gutter, nocombine = true },
    BlinkIndentOrange            = { fg = c.orange, nocombine = true },
    BlinkIndentViolet            = { fg = c.purple, nocombine = true },
    BlinkIndentBlue              = { fg = c.blue, nocombine = true },
    BlinkIndentOrangeUnderline   = { sp = c.orange, underline = true },
    BlinkIndentVioletUnderline   = { sp = c.purple, underline = true },
    BlinkIndentBlueUnderline     = { sp = c.blue, underline = true },

    -- which-key.nvim
    WhichKey                     = { fg = c.cyan },
    WhichKeyGroup                = { fg = c.blue },
    WhichKeyDesc                 = { fg = c.magenta },
    WhichKeySeparator            = { fg = c.comment },
    WhichKeyNormal               = { bg = c.bg_float },
    WhichKeyValue                = { fg = c.dark5 },

    -- bufferline.nvim
    BufferLineIndicatorSelected  = { fg = c.git.change },

    -- trouble.nvim
    TroubleText                  = { fg = c.fg_dark },
    TroubleCount                 = { fg = c.magenta, bg = c.fg_gutter },
    TroubleNormal                = { fg = c.fg, bg = c.bg_sidebar },

    -- gitsigns.nvim and mini.diff (SVN signs)
    GitSignsAdd                  = { fg = c.git.add },
    GitSignsChange               = { fg = c.git.change },
    GitSignsDelete               = { fg = c.git.delete },
    MiniDiffSignAdd              = { fg = c.git.add },
    MiniDiffSignChange           = { fg = c.git.change },
    MiniDiffSignDelete           = { fg = c.git.delete },
    MiniDiffOverAdd              = "DiffAdd",
    MiniDiffOverChange           = "DiffText",
    MiniDiffOverContext          = "DiffChange",
    MiniDiffOverDelete           = "DiffDelete",

    -- neogit
    NeogitBranch                 = { fg = c.magenta },
    NeogitRemote                 = { fg = c.purple },
    NeogitHunkHeader             = { fg = c.fg, bg = c.bg_highlight },
    NeogitHunkHeaderHighlight    = { fg = c.blue, bg = c.fg_gutter },
    NeogitDiffContextHighlight   = { fg = c.fg_dark, bg = blend(c.fg_gutter, 0.5) },
    NeogitDiffDeleteHighlight    = { fg = c.git.delete, bg = c.diff.delete },
    NeogitDiffAddHighlight       = { fg = c.git.add, bg = c.diff.add },

    -- mini.icons
    MiniIconsGrey                = { fg = c.fg },
    MiniIconsPurple              = { fg = c.purple },
    MiniIconsBlue                = { fg = c.blue },
    MiniIconsAzure               = { fg = c.info },
    MiniIconsCyan                = { fg = c.teal },
    MiniIconsGreen               = { fg = c.green },
    MiniIconsYellow              = { fg = c.yellow },
    MiniIconsOrange              = { fg = c.orange },
    MiniIconsRed                 = { fg = c.red },

    -- flash.nvim
    FlashBackdrop                = { fg = c.dark3 },
    FlashLabel                   = { fg = c.fg, bg = c.magenta2, bold = true },

    -- nvim-dap
    DapStoppedLine               = { bg = blend(c.warning, 0.1) },

    -- grug-far.nvim
    GrugFarHelpHeader            = { fg = c.comment },
    GrugFarHelpHeaderKey         = { fg = c.cyan },
    GrugFarInputLabel            = { fg = c.blue1 },
    GrugFarInputPlaceholder      = { fg = c.dark3 },
    GrugFarResultsChangeIndicator = { fg = c.git.change },
    GrugFarResultsHeader         = { fg = c.orange },
    GrugFarResultsLineColumn     = { fg = c.dark3 },
    GrugFarResultsLineNo         = { fg = c.dark3 },
    GrugFarResultsMatch          = { fg = c.black, bg = c.red },
    GrugFarResultsStats          = { fg = c.blue },

    -- lazy.nvim
    LazyProgressDone             = { fg = c.magenta2, bold = true },
    LazyProgressTodo             = { fg = c.fg_gutter, bold = true },

    -- time-machine.nvim: it keeps a group the colorscheme set, and otherwise uses its own Gruvbox colors.
    TimeMachineCurrent           = { bg = c.bg_highlight },
    TimeMachineTimeline          = { fg = c.yellow, bold = true },
    TimeMachineTimelineAlt       = { fg = c.dark5 },
    TimeMachineKeymap            = { fg = c.green1, italic = true },
    TimeMachineInfo              = { fg = c.dark5, italic = true },
    TimeMachineSeq               = { fg = c.red, bold = true },
    TimeMachineTag               = { fg = c.magenta, bold = true },
    TimeMachineNormal            = "NormalFloat",
    TimeMachineBorder            = "FloatBorder",

    -- obsidian.nvim. Its ui.hl_groups option overwrites these with its own colors unless the config sets it to vim.NIL.
    ObsidianTodo                 = { fg = c.blue, bold = true },
    ObsidianDone                 = { fg = c.green1, bold = true },
    ObsidianRightArrow           = { fg = c.orange, bold = true },
    ObsidianTilde                = { fg = c.red, bold = true },
    ObsidianImportant            = { fg = c.error, bold = true },
    ObsidianBullet               = { fg = c.blue5, bold = true },
    ObsidianRefText              = { fg = c.magenta, underline = true },
    ObsidianExtLinkIcon          = { fg = c.magenta },
    ObsidianTag                  = { fg = c.blue5, italic = true },
    ObsidianBlockID              = { fg = c.blue5, italic = true },
    ObsidianHighlightText        = { bg = blend(c.yellow, 0.3) },
    obsidiantodo                 = "ObsidianTodo",
    obsidiandone                 = "ObsidianDone",
    obsidianrightarrow           = "ObsidianRightArrow",
    obsidiantilde                = "ObsidianTilde",
    obsidianimportant            = "ObsidianImportant",
  }

  for kind in pairs(vim.lsp.protocol.CompletionItemKind) do
    if type(kind) == "string" then
      ret["BlinkCmpKind" .. kind] = "LspKind" .. kind
    end
  end
  for i, color in ipairs(c.rainbow) do
    ret["SnacksIndent" .. i] = { fg = color, nocombine = true }
  end
  return ret
end

return M
