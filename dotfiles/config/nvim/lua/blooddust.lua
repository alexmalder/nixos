vim.cmd("hi clear")
if vim.fn.exists("syntax_on") then
  vim.cmd("syntax reset")
end

vim.o.termguicolors = true
vim.o.background = "dark"
vim.g.colors_name = "blooddust"

local c = {
  bg        = "#000000",
  fg        = "#9E7878",
  cursor    = "#b54545",
  cursor_fg = "#000000",
  sel_bg    = "#3b1c1c",
  sel_fg    = "#c4a3a3",

  -- Базовая палитра (0-15)
  black     = "#171212", -- color0
  red       = "#9e3c3c", -- color1
  green     = "#6f8769", -- color2
  yellow    = "#9c8265", -- color3
  blue      = "#5a6f82", -- color4
  magenta   = "#8c5a73", -- color5
  cyan      = "#5a8280", -- color6
  white     = "#9E7878", -- color7

  br_black  = "#5e4747", -- color8
  br_red    = "#bd5555", -- color9
  br_green  = "#8ba385", -- color10
  br_yellow = "#b89d7e", -- color11
  br_blue   = "#758ca1", -- color12
  br_magenta= "#a8748e", -- color13
  br_cyan   = "#759e9c", -- color14
  br_white  = "#c4a3a3", -- color15

  -- Дополнительные оттенки для UI (плавный контраст на #000000)
  bg_alt    = "#0d0909",
  bg_float  = "#120d0d",
  border    = "#2e2020",
}

local hl = function(group, opts)
  vim.api.nvim_set_hl(0, group, opts)
end

-- === Интерфейс (UI) ===
hl("Normal",       { fg = c.fg, bg = c.bg })
hl("Cursor",       { fg = c.cursor_fg, bg = c.cursor })
hl("CursorLine",   { bg = c.bg_alt })
hl("CursorColumn", { bg = c.bg_alt })
hl("ColorColumn",  { bg = c.black })
hl("LineNr",       { fg = c.br_black })
hl("CursorLineNr", { fg = c.br_red, bold = true })
hl("SignColumn",   { bg = c.bg })
hl("FoldColumn",   { fg = c.br_black, bg = c.bg })
hl("Folded",       { fg = c.br_black, bg = c.black })
hl("VertSplit",    { fg = c.border, bg = c.bg })
hl("WinSeparator", { fg = c.border, bg = c.bg })

-- Выделение и поиск
hl("Visual",       { fg = c.sel_fg, bg = c.sel_bg })
hl("VisualNOS",    { fg = c.sel_fg, bg = c.sel_bg })
hl("Search",       { fg = c.bg, bg = c.yellow })
hl("IncSearch",    { fg = c.bg, bg = c.br_red, bold = true })
hl("CurSearch",    { fg = c.bg, bg = c.br_red, bold = true })
hl("MatchParen",   { fg = c.br_white, bg = c.sel_bg, bold = true })

-- Меню автодополнения (Pmenu) - БЕЗ ФОНА
hl("Pmenu",        { fg = c.fg, bg = "NONE" })
hl("PmenuSel",     { fg = c.br_white, bg = "NONE", bold = true, underline = true })
hl("PmenuSbar",    { bg = "NONE" })
hl("PmenuThumb",   { bg = "NONE" })

-- Статусная строка — БЕЗ ФОНА
hl("StatusLine",   { fg = c.fg, bg = "NONE" })
hl("StatusLineNC", { fg = c.br_black, bg = "NONE" })

hl("TabLine",      { fg = c.br_black, bg = c.bg_alt })
hl("TabLineFill",  { bg = c.bg })
hl("TabLineSel",   { fg = c.br_white, bg = c.sel_bg, bold = true })
hl("WildMenu",     { fg = c.bg, bg = c.red })

-- Системные сообщения
hl("ErrorMsg",     { fg = c.br_red, bold = true })
hl("WarningMsg",   { fg = c.br_yellow, bold = true })
hl("MoreMsg",      { fg = c.green })
hl("ModeMsg",      { fg = c.fg, bold = true })
hl("Question",     { fg = c.cyan })
hl("Directory",    { fg = c.blue })
hl("Title",        { fg = c.br_red, bold = true })
hl("NonText",      { fg = c.border })
hl("SpecialKey",   { fg = c.border })
hl("Whitespace",   { fg = c.black })

-- === Базовый синтаксис ===
hl("Comment",      { fg = c.br_black, italic = true })
hl("Constant",     { fg = c.br_yellow })
hl("String",       { fg = c.green })
hl("Character",    { fg = c.br_green })
hl("Number",       { fg = c.yellow })
hl("Boolean",      { fg = c.br_yellow })
hl("Float",        { fg = c.yellow })

hl("Identifier",   { fg = c.fg })
hl("Function",     { fg = c.blue })

hl("Statement",    { fg = c.red })
hl("Conditional",  { fg = c.red })
hl("Repeat",       { fg = c.red })
hl("Label",        { fg = c.br_red })
hl("Operator",     { fg = c.br_white })
hl("Keyword",      { fg = c.red })
hl("Exception",    { fg = c.br_red })

hl("PreProc",      { fg = c.magenta })
hl("Include",      { fg = c.magenta })
hl("Define",       { fg = c.magenta })
hl("Macro",        { fg = c.br_magenta })
hl("PreCondit",    { fg = c.magenta })

hl("Type",         { fg = c.cyan })
hl("StorageClass", { fg = c.magenta })
hl("Structure",    { fg = c.cyan })
hl("Typedef",      { fg = c.br_cyan })

hl("Special",      { fg = c.br_cyan })
hl("SpecialChar",  { fg = c.br_magenta })
hl("Tag",          { fg = c.red })
hl("Delimiter",    { fg = c.br_black })
hl("SpecialComment",{ fg = c.br_black, bold = true })
hl("Debug",        { fg = c.br_red })

hl("Underlined",   { underline = true })
hl("Ignore",       { fg = c.br_black })
hl("Error",        { fg = c.br_red, undercurl = true })
hl("Todo",         { fg = c.bg, bg = c.br_yellow, bold = true })

-- === Diff ===
hl("DiffAdd",      { fg = c.br_green, bg = "#141c13" })
hl("DiffChange",   { fg = c.br_yellow, bg = "#1c1813" })
hl("DiffDelete",   { fg = c.br_red, bg = "#1f1111" })
hl("DiffText",     { fg = c.br_white, bg = "#2e2418", bold = true })

-- === LSP & Диагностика ===
hl("DiagnosticError", { fg = c.br_red })
hl("DiagnosticWarn",  { fg = c.br_yellow })
hl("DiagnosticInfo",  { fg = c.br_blue })
hl("DiagnosticHint",  { fg = c.br_cyan })
hl("DiagnosticOk",    { fg = c.br_green })

hl("DiagnosticUnderlineError", { sp = c.br_red, undercurl = true })
hl("DiagnosticUnderlineWarn",  { sp = c.br_yellow, undercurl = true })
hl("DiagnosticUnderlineInfo",  { sp = c.br_blue, undercurl = true })
hl("DiagnosticUnderlineHint",  { sp = c.br_cyan, undercurl = true })

-- === Treesitter ===
hl("@variable",           { fg = c.fg })
hl("@variable.builtin",   { fg = c.br_magenta })
hl("@variable.parameter", { fg = c.br_white })
hl("@variable.member",    { fg = c.fg })

hl("@constant",           { link = "Constant" })
hl("@constant.builtin",   { fg = c.br_yellow, bold = true })

-- Модули и пакеты (context, fmt, os) — оставляем бледно-розовым (c.fg)
hl("@module",             { fg = c.fg })
hl("@namespace",          { fg = c.fg })
hl("@package",            { fg = c.fg })

hl("@string",             { link = "String" })
hl("@string.escape",      { fg = c.br_cyan })
hl("@string.regex",       { fg = c.br_yellow })

-- Функции: 
-- определения (func myFunc) — темный синий (c.blue)
-- вызовы (Background()) — приглушенный светло-синий (c.br_blue) для low contrast
hl("@function",           { fg = c.blue })
hl("@function.builtin",   { fg = c.br_blue })
hl("@function.call",      { fg = c.br_blue }) 
hl("@method",             { fg = c.blue })
hl("@method.call",        { fg = c.br_blue })
hl("@constructor",        { fg = c.br_cyan })

hl("@keyword",            { link = "Keyword" })
hl("@keyword.function",   { fg = c.magenta })
hl("@keyword.return",     { fg = c.br_red })
hl("@keyword.operator",   { fg = c.red })

hl("@type",               { link = "Type" })
hl("@type.builtin",       { fg = c.br_cyan })
hl("@property",           { fg = c.br_white })
hl("@attribute",          { fg = c.magenta })

hl("@punctuation.delimiter", { fg = c.br_black })
hl("@punctuation.bracket",   { fg = c.fg })
hl("@punctuation.special",   { fg = c.br_red })

hl("@tag",                { fg = c.red })
hl("@tag.attribute",      { fg = c.yellow })
hl("@tag.delimiter",      { fg = c.br_black })

hl("@markup.heading",     { fg = c.br_red, bold = true })
hl("@markup.link",        { fg = c.br_blue, underline = true })
hl("@markup.raw",         { fg = c.green })
hl("@markup.list",        { fg = c.red })

-- === Большие попапы (LSP hover, signature help и т.д.) — БЕЗ ФОНА ===
hl("NormalFloat",  { fg = c.fg, bg = "NONE" })
hl("FloatBorder",  { fg = c.border, bg = "NONE" })
hl("FloatTitle",   { fg = c.br_red, bg = "NONE", bold = true })

-- lsp

hl("@lsp.type.interface", { fg = c.yellow })
hl("@lsp.type.struct", { fg = c.yellow })
hl("@lsp.type.property", { fg = c.green })
hl("@lsp.type.function", { fg = c.blue })
hl("@lsp.type.method", { fg = c.blue })
hl("@lsp.type.namespace", { fg = c.cyan })
hl("@lsp.type.package", { fg = c.cyan })
hl("@lsp.mod.defaultLibrary", { fg = c.fg })
--hl("@lsp.mod.declaration", { style = "bold" })
hl("@lsp.mod.deprecated", { fg = c.red })
hl("@lsp.type.variable", { fg = c.fg })
hl("@lsp.type.parameter", { fg = c.orange })
hl("@lsp.type.enumMember", { fg = c.blue })

-- === Встроенный терминал Neovim ===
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
