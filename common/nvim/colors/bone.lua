-- Bone: old paper, ink and garnet. Same palette as zed/themes/bone.json.
vim.cmd("highlight clear")
vim.o.background = "light"
vim.g.colors_name = "bone"

local c = {
  bone = "#dcdacb", paper = "#f4f2e6", line = "#e8e6d8", shade = "#c4c1b0", edge = "#8f8b7c",
  ink = "#151318", muted = "#55524a", comment = "#6b675c", slate = "#3b3750", hint = "#77718c",
  garnet = "#7a1f22", red = "#a23a34", green = "#52632f", amber = "#8a5a12",
  blue = "#3f4a80", plum = "#6d3f6b", teal = "#2f6664",
  bg_red = "#f0dcd2", bg_green = "#e2e6cc", bg_amber = "#efe3c2", match = "#e9d3a4",
}

local groups = {
  -- Editor
  Normal = { fg = c.ink, bg = c.paper },
  Cursor = { fg = c.paper, bg = c.garnet },
  CursorLine = { bg = c.line },
  ColorColumn = { bg = c.line },
  LineNr = { fg = c.edge },
  CursorLineNr = { fg = c.garnet, bg = c.line, bold = true },
  SignColumn = { fg = c.edge },
  FoldColumn = { fg = c.edge },
  Folded = { fg = c.muted, bg = c.bone },
  EndOfBuffer = { fg = c.shade },
  NonText = { fg = c.shade },
  Whitespace = { fg = c.shade },
  WinSeparator = { fg = c.edge },
  Visual = { fg = c.paper, bg = c.slate }, -- inverted, like an old terminal
  MatchParen = { fg = c.garnet, bg = c.shade, bold = true },
  Search = { fg = c.ink, bg = c.match },
  CurSearch = { fg = c.paper, bg = c.garnet },
  IncSearch = { link = "CurSearch" },
  Substitute = { link = "CurSearch" },
  Directory = { fg = c.blue, bold = true },
  Title = { fg = c.garnet, bold = true },
  Conceal = { fg = c.comment },
  QuickFixLine = { bg = c.shade, bold = true },

  -- Messages
  MsgArea = { fg = c.ink, bg = c.bone },
  ModeMsg = { fg = c.garnet, bold = true },
  MoreMsg = { fg = c.green, bold = true },
  Question = { fg = c.green, bold = true },
  ErrorMsg = { fg = c.red, bold = true },
  WarningMsg = { fg = c.amber, bold = true },
  OkMsg = { fg = c.green },

  -- Popups and menus
  NormalFloat = { fg = c.ink, bg = c.paper },
  FloatBorder = { fg = c.ink, bg = c.paper },
  FloatTitle = { fg = c.paper, bg = c.garnet, bold = true },
  FloatFooter = { fg = c.muted, bg = c.paper },
  Pmenu = { fg = c.ink, bg = c.bone },
  PmenuSel = { fg = c.paper, bg = c.garnet },
  PmenuKind = { fg = c.comment, bg = c.bone },
  PmenuKindSel = { link = "PmenuSel" },
  PmenuExtra = { fg = c.comment, bg = c.bone },
  PmenuExtraSel = { link = "PmenuSel" },
  PmenuMatch = { fg = c.red, bold = true },
  PmenuMatchSel = { bold = true, underline = true },
  PmenuBorder = { fg = c.ink, bg = c.bone },
  PmenuSbar = { bg = c.shade },
  PmenuThumb = { bg = c.edge },
  WildMenu = { link = "PmenuSel" },
  ComplMatchIns = { fg = c.hint },
  PreInsert = { fg = c.hint },

  -- Bars (lua/bars.lua): light edge + dark edge = raised button
  StatusLine = { fg = c.ink, bg = c.bone },
  StatusLineNC = { fg = c.muted, bg = c.bone },
  BarMode = { fg = c.paper, bg = c.garnet, bold = true },
  BarMuted = { fg = c.muted, bg = c.bone },
  BarError = { fg = c.red, bg = c.bone, bold = true },
  BarWarn = { fg = c.amber, bg = c.bone, bold = true },
  BarScroll = { fg = c.garnet, bg = c.bone },
  TabLine = { fg = c.muted, bg = c.shade },
  TabLineFill = { fg = c.edge, bg = c.shade },
  TabLineSel = { fg = c.ink, bg = c.paper, bold = true },
  TabEdge = { fg = c.edge, bg = c.shade },
  TabEdgeSel = { fg = c.garnet, bg = c.paper },

  -- Start screen (lua/start.lua)
  StartArt = { fg = c.ink },
  StartQuote = { fg = c.red },
  StartMuted = { fg = c.edge },
  StartKey = { fg = c.garnet, bold = true },

  -- Syntax
  Comment = { fg = c.comment },
  Keyword = { fg = c.garnet, bold = true },
  Statement = { fg = c.garnet, bold = true },
  Conditional = { link = "Keyword" },
  Repeat = { link = "Keyword" },
  StorageClass = { link = "Keyword" },
  Structure = { link = "Keyword" },
  Function = { fg = c.blue },
  Identifier = { fg = c.ink },
  String = { fg = c.green },
  Character = { fg = c.green },
  Number = { fg = c.amber },
  Boolean = { fg = c.amber },
  Float = { fg = c.amber },
  Constant = { fg = c.amber },
  Special = { fg = c.amber },
  SpecialChar = { fg = c.amber },
  Type = { fg = c.teal },
  PreProc = { fg = c.plum },
  Macro = { fg = c.plum },
  Label = { fg = c.plum },
  Operator = { fg = c.slate },
  Delimiter = { fg = c.slate },
  Tag = { fg = c.garnet },
  Underlined = { fg = c.blue, underline = true },
  Error = { fg = c.red, bold = true },
  Todo = { fg = c.ink, bg = c.match, bold = true },
  Added = { fg = c.green },
  Changed = { fg = c.amber },
  Removed = { fg = c.red },

  -- Treesitter and LSP names that differ from the classic groups
  ["@variable"] = { fg = c.ink },
  ["@variable.builtin"] = { fg = c.garnet },
  ["@property"] = { fg = c.slate },
  ["@variable.member"] = { fg = c.slate },
  ["@constructor"] = { fg = c.teal },
  ["@module"] = { fg = c.ink },
  ["@attribute"] = { fg = c.plum },
  ["@markup.link"] = { fg = c.blue },
  ["@markup.link.url"] = { fg = c.teal, underline = true },
  ["@markup.raw"] = { fg = c.green },
  ["@lsp.type.namespace"] = { fg = c.ink },
  ["@lsp.type.enumMember"] = { fg = c.teal },
  ["@lsp.type.selfKeyword"] = { fg = c.garnet },
  ["@lsp.type.builtinType"] = { fg = c.teal },
  ["@lsp.type.formatSpecifier"] = { fg = c.amber },
  ["@lsp.type.macro"] = { fg = c.plum },
  ["@lsp.type.lifetime"] = { fg = c.plum },
  LspReferenceText = { bg = c.shade },
  LspReferenceRead = { bg = c.shade },
  LspReferenceWrite = { bg = c.shade, underline = true },
  LspInlayHint = { fg = c.hint },
  LspSignatureActiveParameter = { fg = c.garnet, bold = true },

  -- Rust's classic syntax file, used until rust-analyzer finishes loading
  rustModPath = { fg = c.ink },
  rustEnumVariant = { fg = c.teal },
  rustSelf = { fg = c.garnet },

  -- Diagnostics
  DiagnosticError = { fg = c.red },
  DiagnosticWarn = { fg = c.amber },
  DiagnosticInfo = { fg = c.blue },
  DiagnosticHint = { fg = c.hint },
  DiagnosticOk = { fg = c.green },
  DiagnosticUnderlineError = { sp = c.red, underline = true },
  DiagnosticUnderlineWarn = { sp = c.amber, underline = true },
  DiagnosticUnderlineInfo = { sp = c.blue, underline = true },
  DiagnosticUnderlineHint = { sp = c.hint, underline = true },
  DiagnosticUnnecessary = { fg = c.edge },
  SpellBad = { sp = c.red, underline = true },
  SpellCap = { sp = c.amber, underline = true },

  -- Diffs and Git
  DiffAdd = { bg = c.bg_green },
  DiffChange = { bg = c.bg_amber },
  DiffDelete = { fg = c.red, bg = c.bg_red },
  DiffText = { bg = c.match, bold = true },
  MiniDiffSignAdd = { fg = c.green },
  MiniDiffSignChange = { fg = c.amber },
  MiniDiffSignDelete = { fg = c.red },

  -- mini.nvim windows
  MiniPickMatchCurrent = { fg = c.paper, bg = c.garnet },
  MiniPickMatchRanges = { fg = c.red, bold = true },
  MiniPickMatchMarked = { bg = c.shade },
  MiniPickBorderText = { fg = c.paper, bg = c.garnet, bold = true },
  MiniPickPrompt = { fg = c.garnet, bg = c.paper, bold = true },
  MiniPickPromptPrefix = { fg = c.garnet, bg = c.paper, bold = true },
  MiniPickPromptCaret = { fg = c.garnet, bg = c.paper },
  MiniFilesTitle = { fg = c.muted, bg = c.shade },
  MiniFilesTitleFocused = { fg = c.paper, bg = c.garnet, bold = true },
  MiniFilesCursorLine = { fg = c.paper, bg = c.garnet },
  MiniClueDescGroup = { fg = c.garnet, bold = true },
  MiniClueNextKey = { fg = c.garnet, bold = true },
  MiniClueNextKeyWithPostkeys = { fg = c.red, bold = true },
  MiniClueSeparator = { fg = c.edge },
}
for name, spec in pairs(groups) do
  vim.api.nvim_set_hl(0, name, spec)
end

-- Colors for :terminal
local ansi = {
  "#151318", "#a23a34", "#52632f", "#8a5a12", "#3f4a80", "#6d3f6b", "#2f6664", "#c4c1b0",
  "#6b675c", "#7a1f22", "#3f4d24", "#6e470c", "#2f3866", "#553054", "#224d4b", "#f4f2e6",
}
for i, color in ipairs(ansi) do
  vim.g["terminal_color_" .. (i - 1)] = color
end
