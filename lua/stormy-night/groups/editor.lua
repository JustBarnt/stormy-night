-- The editor's own groups: windows, menus, search, diagnostics, diff, spelling. Floats are a shade lighter than the
-- editor.
local Util = require("stormy-night.util")

local M = {}

---@param c stormy-night.Colors
---@param opts stormy-night.Config
---@return table<string, vim.api.keyset.highlight|string>
function M.get(c, opts)
  local blend = function(color, alpha)
    return Util.blend(color, alpha, c.bg)
  end
  -- stylua: ignore
  return {
    Normal                      = { fg = c.fg, bg = opts.transparent and c.none or c.bg },
    NormalNC                    = { fg = c.fg, bg = opts.transparent and c.none or c.bg },
    NormalSB                    = { fg = c.fg_sidebar, bg = c.bg_sidebar },
    NormalFloat                 = { fg = c.fg_float, bg = c.bg_float },
    FloatBorder                 = { fg = c.border_highlight, bg = c.bg_float },
    FloatTitle                  = { fg = c.border_highlight, bg = c.bg_float, bold = true },
    FloatFooter                 = { fg = c.dark5, bg = c.bg_float },
    ColorColumn                 = { bg = c.black },
    Conceal                     = { fg = c.dark5 },
    Cursor                      = { fg = c.bg, bg = c.fg },
    lCursor                     = { fg = c.bg, bg = c.fg },
    CursorIM                    = { fg = c.bg, bg = c.fg },
    CursorColumn                = { bg = c.bg_highlight },
    CursorLine                  = { bg = c.bg_highlight },
    Directory                   = { fg = c.blue },
    EndOfBuffer                 = { fg = c.bg },
    ErrorMsg                    = { fg = c.error },
    VertSplit                   = { fg = c.border },
    WinSeparator                = { fg = c.border, bold = true },
    Folded                      = { fg = c.blue, bg = c.fg_gutter },
    FoldColumn                  = { fg = c.comment },
    SignColumn                  = { fg = c.fg_gutter },
    SignColumnSB                = { fg = c.fg_gutter, bg = c.bg_sidebar },
    Substitute                  = { fg = c.black, bg = c.red },
    LineNr                      = { fg = c.fg_gutter },
    LineNrAbove                 = { fg = c.fg_gutter },
    LineNrBelow                 = { fg = c.fg_gutter },
    CursorLineNr                = { fg = c.orange, bold = true },
    MatchParen                  = { fg = c.orange, bold = true },
    ModeMsg                     = { fg = c.fg_dark, bold = true },
    MsgArea                     = { fg = c.fg_dark },
    MoreMsg                     = { fg = c.blue },
    NonText                     = { fg = c.dark3 },
    Pmenu                       = { fg = c.fg, bg = c.bg_popup },
    PmenuSel                    = { bg = blend(c.fg_gutter, 0.8) },
    PmenuMatch                  = { fg = c.blue1, bg = c.bg_popup },
    PmenuMatchSel               = { fg = c.blue1, bg = blend(c.fg_gutter, 0.8) },
    PmenuSbar                   = { bg = Util.blend(c.bg_popup, 0.95, c.fg) },
    PmenuThumb                  = { bg = c.fg_gutter },
    Question                    = { fg = c.blue },
    QuickFixLine                = { bg = c.bg_visual, bold = true },
    Search                      = { fg = c.fg, bg = c.bg_search },
    IncSearch                   = { fg = c.black, bg = c.orange },
    CurSearch                   = "IncSearch",
    SpecialKey                  = { fg = c.dark3 },
    SpellBad                    = { sp = c.error, undercurl = true },
    SpellCap                    = { sp = c.warning, undercurl = true },
    SpellLocal                  = { sp = c.info, undercurl = true },
    SpellRare                   = { sp = c.hint, undercurl = true },
    StatusLine                  = { fg = c.fg_sidebar, bg = c.bg_statusline },
    -- dark5 stays readable on bg_statusline
    StatusLineNC                = { fg = c.dark5, bg = c.bg_statusline },
    TabLine                     = { fg = c.dark5, bg = c.bg_statusline },
    TabLineFill                 = { bg = opts.transparent and c.none or c.black },
    TabLineSel                  = { fg = c.black, bg = c.blue },
    Title                       = { fg = c.blue, bold = true },
    Visual                      = { bg = c.bg_visual },
    VisualNOS                   = { bg = c.bg_visual },
    WarningMsg                  = { fg = c.warning },
    Whitespace                  = { fg = c.fg_gutter },
    WildMenu                    = { bg = c.bg_visual },
    WinBar                      = "StatusLine",
    WinBarNC                    = "StatusLineNC",

    -- LSP
    LspReferenceText            = { bg = c.fg_gutter },
    LspReferenceRead            = { bg = c.fg_gutter },
    LspReferenceWrite           = { bg = c.fg_gutter },
    LspSignatureActiveParameter = { bg = blend(c.bg_visual, 0.4), bold = true },
    LspCodeLens                 = { fg = c.comment },
    LspInlayHint                = { fg = c.dark3, bg = blend(c.blue7, 0.1) },
    LspInfoBorder               = { fg = c.border_highlight, bg = c.bg_float },
    ComplHint                   = { fg = c.terminal_black },

    -- Diagnostics
    DiagnosticError             = { fg = c.error },
    DiagnosticWarn              = { fg = c.warning },
    DiagnosticInfo              = { fg = c.info },
    DiagnosticHint              = { fg = c.hint },
    DiagnosticOk                = { fg = c.green1 },
    DiagnosticUnnecessary       = { fg = c.terminal_black },
    DiagnosticDeprecated        = { strikethrough = true },
    DiagnosticVirtualTextError  = { fg = c.error, bg = blend(c.error, 0.1) },
    DiagnosticVirtualTextWarn   = { fg = c.warning, bg = blend(c.warning, 0.1) },
    DiagnosticVirtualTextInfo   = { fg = c.info, bg = blend(c.info, 0.1) },
    DiagnosticVirtualTextHint   = { fg = c.hint, bg = blend(c.hint, 0.1) },
    DiagnosticUnderlineError    = { undercurl = true, sp = c.error },
    DiagnosticUnderlineWarn     = { undercurl = true, sp = c.warning },
    DiagnosticUnderlineInfo     = { undercurl = true, sp = c.info },
    DiagnosticUnderlineHint     = { undercurl = true, sp = c.hint },

    -- Diff
    DiffAdd                     = { bg = c.diff.add },
    DiffChange                  = { bg = c.diff.change },
    DiffDelete                  = { bg = c.diff.delete },
    DiffText                    = { bg = c.diff.text },
    Added                       = { fg = c.git.add },
    Changed                     = { fg = c.git.change },
    Removed                     = { fg = c.git.delete },
    diffAdded                   = { fg = c.git.add, bg = c.diff.add },
    diffRemoved                 = { fg = c.git.delete, bg = c.diff.delete },
    diffChanged                 = { fg = c.git.change, bg = c.diff.change },
    diffOldFile                 = { fg = c.blue1, bg = c.diff.delete },
    diffNewFile                 = { fg = c.blue1, bg = c.diff.add },
    diffFile                    = { fg = c.blue },
    diffLine                    = { fg = c.comment },
    diffIndexLine               = { fg = c.magenta },

    -- Health, help, quickfix, debugging
    healthError                 = { fg = c.error },
    healthSuccess               = { fg = c.green1 },
    healthWarning               = { fg = c.warning },
    helpCommand                 = { fg = c.blue, bg = c.terminal_black },
    helpExample                 = { fg = c.comment },
    qfFileName                  = { fg = c.blue },
    qfLineNr                    = { fg = c.dark5 },
    debugBreakpoint             = { fg = c.info, bg = blend(c.info, 0.1) },
    debugPC                     = { bg = c.bg_sidebar },
  }
end

return M
