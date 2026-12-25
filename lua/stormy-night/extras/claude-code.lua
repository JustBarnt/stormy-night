-- A Claude Code theme from the palette (~/.claude/themes/). Only the colors it names change: the rest come from
-- Claude Code's `dark`. Token names: https://code.claude.com/docs/en/terminal-config
local Util = require("stormy-night.util")

local M = {}

---@param c stormy-night.Colors
---@return string[]
function M.generate(c)
  -- c.diff.add and delete are these two at 0.25; changed words are stronger, unchanged context in a diff quieter.
  local function added(alpha)
    return Util.blend(c.green2, alpha, c.bg)
  end
  local function removed(alpha)
    return Util.blend(c.red1, alpha, c.bg)
  end
  -- The bright ANSI colors serve as the shimmer of their normal ones.
  local bright_yellow, bright_blue = c.terminal[12], c.terminal[13]

  -- Pairs, not a map: the file keeps this order, so regenerating it changes only the lines whose colors changed.
  local tokens = {
    { "claude", c.orange },
    { "claudeShimmer", bright_yellow },
    { "text", c.fg },
    { "inverseText", c.bg },
    { "inactive", c.dark5 },
    { "inactiveShimmer", c.fg_dark },
    { "subtle", c.dark3 },
    { "suggestion", c.blue },
    { "permission", c.blue },
    { "permissionShimmer", bright_blue },
    { "remember", c.cyan },
    { "success", c.green },
    { "error", c.red },
    { "warning", c.warning },
    { "warningShimmer", bright_yellow },
    { "merged", c.magenta },
    { "promptBorder", c.comment },
    { "promptBorderShimmer", c.fg_dark },
    { "planMode", c.teal },
    { "autoAccept", c.magenta },
    { "bashBorder", c.magenta2 },
    { "ide", c.blue1 },
    { "fastMode", c.orange },
    { "fastModeShimmer", bright_yellow },
    { "diffAdded", c.diff.add },
    { "diffRemoved", c.diff.delete },
    { "diffAddedDimmed", added(0.15) },
    { "diffRemovedDimmed", removed(0.15) },
    { "diffAddedWord", added(0.45) },
    { "diffRemovedWord", removed(0.45) },
    { "userMessageBackground", c.bg_float },
    { "userMessageBackgroundHover", c.fg_gutter },
    { "bashMessageBackgroundColor", c.bg_highlight },
    { "memoryBackgroundColor", c.bg_highlight },
    { "selectionBg", c.bg_visual },
    { "composerSidebarBackground", c.bg_statusline },
    { "rate_limit_fill", c.blue },
    { "rate_limit_empty", c.fg_gutter },
    { "briefLabelYou", c.cyan },
    { "briefLabelClaude", c.orange },
    { "red_FOR_SUBAGENTS_ONLY", c.red },
    { "blue_FOR_SUBAGENTS_ONLY", c.blue },
    { "green_FOR_SUBAGENTS_ONLY", c.green },
    { "yellow_FOR_SUBAGENTS_ONLY", c.yellow },
    { "purple_FOR_SUBAGENTS_ONLY", c.purple },
    { "orange_FOR_SUBAGENTS_ONLY", c.orange },
    { "pink_FOR_SUBAGENTS_ONLY", c.magenta },
    { "cyan_FOR_SUBAGENTS_ONLY", c.cyan },
  }

  local lines = { "{", '  "name": "Stormy Night",', '  "base": "dark",', '  "overrides": {' }
  for i, token in ipairs(tokens) do
    lines[#lines + 1] = ('    "%s": "%s"%s'):format(token[1], token[2], i < #tokens and "," or "")
  end
  vim.list_extend(lines, { "  }", "}" })
  return lines
end

return M
