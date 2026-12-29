-- blooddust.lua
-- Kanagawa Dragon palette with the restrained contrast of blooddust.
-- UI structure, tab colors, and transparent floating windows are preserved.

vim.cmd("hi clear")
if vim.fn.exists("syntax_on") then
  vim.cmd("syntax reset")
end

vim.o.termguicolors = true
vim.o.background = "dark"
vim.g.colors_name = "blooddust"

local c = {
  -- Kanagawa Dragon palette
  bg          = "#000000", -- dragonBlack0
  bg_alt      = "#000000", -- dragonBlack1
  bg_soft     = "#000000", -- dragonBlack2
  bg_panel    = "#000000", -- dragonBlack3
  bg_raise    = "#000000", -- dragonBlack4
  bg_visual   = "#000000", -- waveBlue1
  bg_search   = "#000000", -- waveBlue2

  fg          = "#a6a69c", -- dragonGray
  fg_soft     = "#9e9b93", -- dragonGray2
  fg_bright   = "#c5c9c5", -- dragonWhite
  fg_dim      = "#625e5a", -- dragonBlack6
  border      = "#393836", -- dragonBlack5

  green         = "#858b7e",
  green_bright  = "#929a8b",

  yellow        = "#aaa18c",
  yellow_bright = "#b9ad91",

  blue          = "#78858a",
  blue_bright   = "#879397",

  magenta       = "#928b92",
  violet        = "#858a96",

  cyan          = "#899694",
  teal          = "#8c929d",

  orange        = "#a58b7e",
  orange_alt    = "#a78c80",

  ash           = "#737c73",
  gray          = "#7a8382",

  -- Selection/cursor accents stay within the Dragon palette.
  cursor      = "#c4746e",
  cursor_fg   = "#0d0c0c",
  sel_bg      = "#223249",
  sel_fg      = "#c5c9c5",

  -- Terminal ANSI colors
  black       = "#0d0c0c",
  white       = "#c5c9c5",
  br_black    = "#625e5a",
  br_red      = "#e46876",
  br_green    = "#87a987",
  br_yellow   = "#e6c384",
  br_blue     = "#8ba4b0",
  br_magenta  = "#938aa9",
  br_cyan     = "#7aa89f",
  br_white    = "#c5c9c5",

  -- Diff backgrounds
  diff_add    = "#1b211a",
  diff_change = "#211e18",
  diff_delete = "#241716",
  diff_text   = "#30251f",
}

local hl = function(group, opts)
  vim.api.nvim_set_hl(0, group, opts)
end

-- === UI ===
hl("Normal",       { fg = c.fg, bg = c.bg })
hl("NormalNC",     { fg = c.fg, bg = c.bg })
hl("Cursor",       { fg = c.cursor_fg, bg = c.cursor })
hl("CursorLine",   { bg = c.bg_alt })
hl("CursorColumn", { bg = c.bg_alt })
hl("ColorColumn",  { bg = c.bg_soft })
hl("LineNr",       { fg = c.fg_dim })
hl("CursorLineNr", { fg = c.red_bright, bold = true })
hl("SignColumn",   { bg = c.bg })
hl("FoldColumn",   { fg = c.fg_dim, bg = c.bg })
hl("Folded",       { fg = c.fg_dim, bg = c.bg_soft })
hl("VertSplit",    { fg = c.border, bg = c.bg })
hl("WinSeparator", { fg = c.border, bg = c.bg })

-- Search and visual mode
hl("Visual",       { fg = c.sel_fg, bg = c.sel_bg })
hl("VisualNOS",    { fg = c.sel_fg, bg = c.sel_bg })
hl("Search",       { fg = c.bg, bg = c.yellow })
hl("IncSearch",    { fg = c.bg, bg = c.red_bright, bold = true })
hl("CurSearch",    { fg = c.bg, bg = c.red_bright, bold = true })
hl("MatchParen",   { fg = c.fg_bright, bg = c.bg_raise, bold = true })

-- Completion menu: transparent, like the original blooddust.
hl("Pmenu",        { fg = c.fg, bg = "NONE" })
hl("PmenuSel",     { fg = c.fg_bright, bg = "NONE", bold = true, underline = true })
hl("PmenuSbar",    { bg = "NONE" })
hl("PmenuThumb",   { bg = "NONE" })

-- Statusline: deliberately not styled beyond the original transparent setup.
hl("StatusLine",   { fg = c.fg, bg = "NONE" })
hl("StatusLineNC", { fg = c.fg_dim, bg = "NONE" })

-- Tab colors intentionally remain exactly as in the original blooddust.
hl("TabLine",      { fg = "#5e4747", bg = "#0d0909" })
hl("TabLineFill",  { bg = "#000000" })
hl("TabLineSel",   { fg = "#c4a3a3", bg = "#3b1c1c", bold = true })
hl("WildMenu",     { fg = c.bg, bg = c.red })

-- System messages
hl("ErrorMsg",     { fg = c.red_bright, bold = true })
hl("WarningMsg",   { fg = c.yellow_bright, bold = true })
hl("MoreMsg",      { fg = c.green })
hl("ModeMsg",      { fg = c.fg, bold = true })
hl("Question",     { fg = c.cyan })
hl("Directory",    { fg = c.blue_bright })
hl("Title",        { fg = c.red_bright, bold = true })
hl("NonText",      { fg = c.border })
hl("SpecialKey",   { fg = c.border })
hl("Whitespace",   { fg = c.bg_raise })

-- === Base syntax ===
hl("Comment",      { fg = c.fg_dim, italic = true })
hl("Constant",     { fg = c.orange })
hl("String",       { fg = c.green })
hl("Character",    { fg = c.green_bright })
hl("Number",       { fg = c.magenta })
hl("Boolean",      { fg = c.orange_alt })
hl("Float",        { fg = c.magenta })

hl("Identifier",   { fg = c.fg })
hl("Function",     { fg = c.blue_bright })

hl("Statement",    { fg = c.violet })
hl("Conditional",  { fg = c.violet })
hl("Repeat",       { fg = c.violet })
hl("Label",        { fg = c.red })
hl("Operator",     { fg = c.fg_soft })
hl("Keyword",      { fg = c.violet })
hl("Exception",    { fg = c.red_bright })

hl("PreProc",      { fg = c.magenta })
hl("Include",      { fg = c.magenta })
hl("Define",       { fg = c.magenta })
hl("Macro",        { fg = c.violet })
hl("PreCondit",    { fg = c.magenta })

hl("Type",         { fg = c.cyan })
hl("StorageClass", { fg = c.violet })
hl("Structure",    { fg = c.cyan })
hl("Typedef",      { fg = c.teal })

hl("Special",      { fg = c.teal })
hl("SpecialChar",  { fg = c.orange_alt })
hl("Tag",          { fg = c.red })
hl("Delimiter",    { fg = c.fg_dim })
hl("SpecialComment",{ fg = c.fg_dim, bold = true })
hl("Debug",        { fg = c.red_bright })

hl("Underlined",   { underline = true })
hl("Ignore",       { fg = c.fg_dim })
hl("Error",        { fg = c.red_bright, undercurl = true })
hl("Todo",         { fg = c.bg, bg = c.yellow_bright, bold = true })

-- === Diff ===
hl("DiffAdd",      { fg = c.green_bright, bg = c.diff_add })
hl("DiffChange",   { fg = c.yellow, bg = c.diff_change })
hl("DiffDelete",   { fg = c.red, bg = c.diff_delete })
hl("DiffText",     { fg = c.fg_bright, bg = c.diff_text, bold = true })

-- === LSP and diagnostics ===
hl("DiagnosticError", { fg = c.red_bright })
hl("DiagnosticWarn",  { fg = c.yellow_bright })
hl("DiagnosticInfo",  { fg = c.blue_bright })
hl("DiagnosticHint",  { fg = c.cyan })
hl("DiagnosticOk",    { fg = c.green_bright })

hl("DiagnosticUnderlineError", { sp = c.red_bright, undercurl = true })
hl("DiagnosticUnderlineWarn",  { sp = c.yellow_bright, undercurl = true })
hl("DiagnosticUnderlineInfo",  { sp = c.blue_bright, undercurl = true })
hl("DiagnosticUnderlineHint",  { sp = c.cyan, undercurl = true })

-- === Treesitter ===
hl("@variable",           { fg = c.fg })
hl("@variable.builtin",   { fg = c.magenta })
hl("@variable.parameter", { fg = c.fg_bright })
hl("@variable.member",    { fg = c.fg })

hl("@constant",           { link = "Constant" })
hl("@constant.builtin",   { fg = c.orange_alt, bold = true })

hl("@module",             { fg = c.fg })
hl("@namespace",          { fg = c.fg })
hl("@package",            { fg = c.fg })

hl("@string",             { link = "String" })
hl("@string.escape",      { fg = c.cyan })
hl("@string.regex",       { fg = c.yellow })

-- Definitions are clearer; calls remain slightly quieter.
hl("@function",           { fg = c.blue_bright })
hl("@function.builtin",   { fg = c.blue })
hl("@function.call",      { fg = c.blue })
hl("@method",             { fg = c.blue_bright })
hl("@method.call",        { fg = c.blue })
hl("@constructor",        { fg = c.cyan })

hl("@keyword",            { link = "Keyword" })
hl("@keyword.function",   { fg = c.magenta })
hl("@keyword.return",     { fg = c.red_bright })
hl("@keyword.operator",   { fg = c.violet })

hl("@type",               { link = "Type" })
hl("@type.builtin",       { fg = c.teal })
hl("@property",           { fg = c.fg_bright })
hl("@attribute",          { fg = c.magenta })

hl("@punctuation.delimiter", { fg = c.fg_dim })
hl("@punctuation.bracket",   { fg = c.fg })
hl("@punctuation.special",   { fg = c.red })

hl("@tag",                { fg = c.red })
hl("@tag.attribute",      { fg = c.yellow })
hl("@tag.delimiter",      { fg = c.fg_dim })

hl("@markup.heading",     { fg = c.red_bright, bold = true })
hl("@markup.link",        { fg = c.blue_bright, underline = true })
hl("@markup.raw",         { fg = c.green })
hl("@markup.list",        { fg = c.violet })

-- === Floating windows ===
-- Keep all popup backgrounds transparent.
hl("NormalFloat",  { fg = c.fg, bg = "NONE" })
hl("FloatBorder",  { fg = c.border, bg = "NONE" })
hl("FloatTitle",   { fg = c.red_bright, bg = "NONE", bold = true })

-- === LSP semantic tokens ===
hl("@lsp.type.interface",       { fg = c.yellow })
hl("@lsp.type.struct",          { fg = c.yellow })
hl("@lsp.type.property",        { fg = c.green })
hl("@lsp.type.function",        { fg = c.blue_bright })
hl("@lsp.type.method",          { fg = c.blue_bright })
hl("@lsp.type.namespace",       { fg = c.cyan })
hl("@lsp.type.package",         { fg = c.cyan })
hl("@lsp.mod.defaultLibrary",   { fg = c.fg })
hl("@lsp.mod.deprecated",       { fg = c.red })
hl("@lsp.type.variable",        { fg = c.fg })
hl("@lsp.type.parameter",       { fg = c.orange })
hl("@lsp.type.enumMember",      { fg = c.blue })

-- === Internal Neovim terminal ===
vim.g.terminal_color_0  = c.black
vim.g.terminal_color_1  = c.red
vim.g.terminal_color_2  = c.green
vim.g.terminal_color_3  = c.yellow
vim.g.terminal_color_4  = c.blue
vim.g.terminal_color_5  = c.magenta
vim.g.terminal_color_6  = c.cyan
vim.g.terminal_color_7  = c.white
vim.g.terminal_color_8  = c.br_black
vim.g.terminal_color_9  = c.br_red
vim.g.terminal_color_10 = c.br_green
vim.g.terminal_color_11 = c.br_yellow
vim.g.terminal_color_12 = c.br_blue
vim.g.terminal_color_13 = c.br_magenta
vim.g.terminal_color_14 = c.br_cyan
vim.g.terminal_color_15 = c.br_white

-- === Telescope ===

-- Main windows: pure black background
hl("TelescopeNormal", {
  fg = c.fg,
  bg = "#000000",
})

hl("TelescopeBorder", {
  fg = c.border,
  bg = "#000000",
})

-- Prompt
hl("TelescopePromptNormal", {
  fg = c.fg,
  bg = "#000000",
})

hl("TelescopePromptBorder", {
  fg = c.border,
  bg = "#000000",
})

hl("TelescopePromptTitle", {
  fg = c.fg_dim,
  bg = "#000000",
})

-- Results
hl("TelescopeResultsNormal", {
  fg = c.fg,
  bg = "#000000",
})

hl("TelescopeResultsBorder", {
  fg = c.border,
  bg = "#000000",
})

hl("TelescopeResultsTitle", {
  fg = c.fg_dim,
  bg = "#000000",
})

-- Preview
hl("TelescopePreviewNormal", {
  fg = c.fg,
  bg = "#000000",
})

hl("TelescopePreviewBorder", {
  fg = c.border,
  bg = "#000000",
})

hl("TelescopePreviewTitle", {
  fg = c.fg_dim,
  bg = "#000000",
})

-- Active selection: dark gray
hl("TelescopeSelection", {
  fg = c.fg_bright,
  bg = "#302e2c",
  bold = true,
})

hl("TelescopeSelectionCaret", {
  fg = c.fg_bright,
  bg = "#302e2c",
})

-- Matching characters
hl("TelescopeMatching", {
  fg = c.yellow,
  bold = true,
})
