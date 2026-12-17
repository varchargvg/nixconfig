-- Nothing-style colour scheme: black, white, greys and one red accent.
vim.cmd("highlight clear")
if vim.fn.exists("syntax_on") == 1 then
  vim.cmd("syntax reset")
end
vim.o.termguicolors = true
vim.o.background = "dark"
vim.g.colors_name = "nothing"

local c = {
  bg = "#000000", bg1 = "#0a0a0a", bg2 = "#141414", bg3 = "#1f1f1f", bg4 = "#2b2b2b",
  grey1 = "#5c5c5c", grey2 = "#707070", grey3 = "#858585", grey4 = "#a3a3a3", grey5 = "#cccccc",
  fg = "#ffffff", red = "#D71921",
}

local function hl(group, opts)
  vim.api.nvim_set_hl(0, group, opts)
end

-- editor UI
hl("Normal", { fg = c.fg, bg = c.bg })
hl("NormalNC", { fg = c.fg, bg = c.bg })
hl("NormalFloat", { fg = c.fg, bg = c.bg1 })
hl("FloatBorder", { fg = c.grey2, bg = c.bg1 })
hl("FloatTitle", { fg = c.fg, bg = c.bg1, bold = true })
hl("Cursor", { fg = c.bg, bg = c.red })
hl("lCursor", { fg = c.bg, bg = c.red })
hl("CursorLine", { bg = c.bg2 })
hl("CursorColumn", { bg = c.bg2 })
hl("ColorColumn", { bg = c.bg2 })
hl("LineNr", { fg = c.grey1 })
hl("CursorLineNr", { fg = c.red, bold = true })
hl("SignColumn", { fg = c.grey2, bg = c.bg })
hl("FoldColumn", { fg = c.grey1, bg = c.bg })
hl("Folded", { fg = c.grey3, bg = c.bg2 })
hl("WinSeparator", { fg = c.bg4 })
hl("VertSplit", { fg = c.bg4 })
hl("StatusLine", { fg = c.fg, bg = c.bg2 })
hl("StatusLineNC", { fg = c.grey2, bg = c.bg1 })
hl("TabLine", { fg = c.grey3, bg = c.bg1 })
hl("TabLineSel", { fg = c.fg, bg = c.bg3, bold = true })
hl("TabLineFill", { bg = c.bg })
hl("WinBar", { fg = c.fg, bg = c.bg })
hl("WinBarNC", { fg = c.grey2, bg = c.bg })
hl("Pmenu", { fg = c.fg, bg = c.bg2 })
hl("PmenuSel", { fg = c.fg, bg = c.red })
hl("PmenuSbar", { bg = c.bg3 })
hl("PmenuThumb", { bg = c.grey2 })
hl("Visual", { bg = c.bg4 })
hl("Search", { fg = c.bg, bg = c.grey5 })
hl("CurSearch", { fg = c.fg, bg = c.red })
hl("IncSearch", { fg = c.fg, bg = c.red })
hl("MatchParen", { fg = c.red, bold = true, underline = true })
hl("NonText", { fg = c.bg4 })
hl("Whitespace", { fg = c.bg4 })
hl("SpecialKey", { fg = c.bg4 })
hl("EndOfBuffer", { fg = c.bg })
hl("Directory", { fg = c.fg, bold = true })
hl("Title", { fg = c.fg, bold = true })
hl("ErrorMsg", { fg = c.red, bold = true })
hl("WarningMsg", { fg = c.red })
hl("MoreMsg", { fg = c.grey5 })
hl("Question", { fg = c.grey5 })
hl("DiffAdd", { fg = c.fg, bg = c.bg3 })
hl("DiffChange", { bg = c.bg2 })
hl("DiffDelete", { fg = c.red, bg = c.bg2 })
hl("DiffText", { fg = c.fg, bg = c.bg4, bold = true })

-- syntax
hl("Comment", { fg = c.grey2, italic = true })
hl("Constant", { fg = c.grey5 })
hl("String", { fg = c.grey4 })
hl("Character", { fg = c.grey4 })
hl("Number", { fg = c.grey5 })
hl("Boolean", { fg = c.grey5 })
hl("Float", { fg = c.grey5 })
hl("Identifier", { fg = c.fg })
hl("Function", { fg = c.fg, bold = true })
hl("Statement", { fg = c.red })
hl("Conditional", { fg = c.red })
hl("Repeat", { fg = c.red })
hl("Label", { fg = c.red })
hl("Keyword", { fg = c.red })
hl("Exception", { fg = c.red })
hl("Operator", { fg = c.grey4 })
hl("PreProc", { fg = c.grey5 })
hl("Include", { fg = c.grey5 })
hl("Define", { fg = c.grey5 })
hl("Macro", { fg = c.grey5 })
hl("Type", { fg = c.grey5, bold = true })
hl("StorageClass", { fg = c.red })
hl("Structure", { fg = c.grey5, bold = true })
hl("Special", { fg = c.grey4 })
hl("Delimiter", { fg = c.grey3 })
hl("Todo", { fg = c.bg, bg = c.red, bold = true })
hl("Error", { fg = c.red })
hl("Underlined", { underline = true })

-- diagnostics
hl("DiagnosticError", { fg = c.red })
hl("DiagnosticWarn", { fg = c.grey5 })
hl("DiagnosticInfo", { fg = c.grey4 })
hl("DiagnosticHint", { fg = c.grey3 })
hl("DiagnosticUnderlineError", { undercurl = true, sp = c.red })
hl("DiagnosticUnderlineWarn", { undercurl = true, sp = c.grey5 })
hl("DiagnosticUnderlineInfo", { undercurl = true, sp = c.grey4 })
hl("DiagnosticUnderlineHint", { undercurl = true, sp = c.grey3 })

-- common plugins
hl("GitSignsAdd", { fg = c.grey5 })
hl("GitSignsChange", { fg = c.grey3 })
hl("GitSignsDelete", { fg = c.red })
hl("TelescopeNormal", { fg = c.fg, bg = c.bg1 })
hl("TelescopeBorder", { fg = c.grey2, bg = c.bg1 })
hl("TelescopeSelection", { fg = c.fg, bg = c.bg3 })
hl("TelescopeMatching", { fg = c.red, bold = true })
hl("NeoTreeNormal", { fg = c.fg, bg = c.bg })
hl("NeoTreeNormalNC", { fg = c.fg, bg = c.bg })
hl("NvimTreeNormal", { fg = c.fg, bg = c.bg })
hl("IblIndent", { fg = c.bg3 })
hl("IblScope", { fg = c.grey1 })
hl("SnacksPickerMatch", { fg = c.red, bold = true })

-- terminal colours inside Neovim
local term = {
  "#000000", "#D71921", "#bdbdbd", "#e0e0e0", "#9e9e9e", "#d6d6d6", "#8a8a8a", "#e8e8e8",
  "#4d4d4d", "#ff4d55", "#cfcfcf", "#f2f2f2", "#b0b0b0", "#ececec", "#9a9a9a", "#ffffff",
}
for i, color in ipairs(term) do
  vim.g["terminal_color_" .. (i - 1)] = color
end
