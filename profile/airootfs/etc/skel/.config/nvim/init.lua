-- SoMaro OS 1.00.1 Early Access - Neovim
-- Palette: white, grey, red, yellow on deep black. No external plugins needed.

vim.g.mapleader = " "
vim.g.maplocalleader = " "

local o = vim.o
local opt = vim.opt

o.background = "dark"
o.termguicolors = true
o.number = true
o.relativenumber = true
o.signcolumn = "yes"
o.tabstop = 4
o.shiftwidth = 4
o.softtabstop = 4
o.expandtab = true
o.smartindent = true
o.wrap = false
o.clipboard = "unnamedplus"
o.ignorecase = true
o.smartcase = true
o.splitright = true
o.splitbelow = true
o.updatetime = 200
o.mouse = "a"
o.undofile = true
o.scrolloff = 6
o.cursorline = true
o.hidden = true
o.showmode = false
o.laststatus = 2
o.wildmenu = true
o.completeopt = "menuone,noinsert,noselect"
o.list = true
o.listchars = "tab:»·,trail:·,nbsp:·"
o.fillchars = { eob = " ", vert = "│" }

-- erase default colours, then paint the SoMaro palette
vim.cmd("highlight clear")
if vim.fn.exists("syntax_on") == 1 then vim.cmd("syntax reset") end
vim.cmd("syntax on")
vim.cmd("filetype plugin indent on")

local c = {
  black = "#07070A",
  panel = "#0E0E14",
  line = "#101017",
  border = "#1E1E26",
  grey = "#9A9AA3",
  dim = "#5A5A66",
  white = "#F5F5F2",
  red = "#E11D2E",
  redlight = "#FF2D3F",
  redbg = "#3A1118",
  yellow = "#FFD60A",
  yellowdim = "#C9A800",
}

local function hl(group, spec)
  vim.api.nvim_set_hl(0, group, spec)
end

hl("Normal", { fg = c.white, bg = c.black })
hl("NormalFloat", { fg = c.white, bg = c.panel })
hl("FloatBorder", { fg = c.red, bg = c.panel })
hl("CursorLine", { bg = c.line })
hl("CursorLineNr", { fg = c.yellow, bold = true })
hl("LineNr", { fg = c.dim })
hl("SignColumn", { bg = c.black })
hl("WinSeparator", { fg = c.border })
hl("VertSplit", { fg = c.border })
hl("EndOfBuffer", { fg = c.black })
hl("NonText", { fg = c.dim })
hl("Comment", { fg = c.grey, italic = true })
hl("Constant", { fg = c.yellow })
hl("String", { fg = c.yellow })
hl("Character", { fg = c.yellow })
hl("Number", { fg = c.yellow })
hl("Boolean", { fg = c.yellow, bold = true })
hl("Identifier", { fg = c.white })
hl("Function", { fg = c.yellow, bold = true })
hl("Statement", { fg = c.red, bold = true })
hl("Keyword", { fg = c.red, bold = true })
hl("Conditional", { fg = c.red })
hl("Operator", { fg = c.grey })
hl("Type", { fg = c.white, bold = true })
hl("Special", { fg = c.redlight })
hl("PreProc", { fg = c.red })
hl("Include", { fg = c.red })
hl("Title", { fg = c.yellow, bold = true })
hl("Directory", { fg = c.yellow })
hl("ErrorMsg", { fg = c.redlight, bold = true })
hl("WarningMsg", { fg = c.yellow, bold = true })
hl("ModeMsg", { fg = c.yellow, bold = true })
hl("MatchParen", { fg = c.black, bg = c.yellow, bold = true })
hl("Visual", { bg = c.redbg })
hl("Search", { fg = c.black, bg = c.yellow })
hl("IncSearch", { fg = c.black, bg = c.red })
hl("Pmenu", { fg = c.white, bg = c.panel })
hl("PmenuSel", { fg = c.black, bg = c.yellow, bold = true })
hl("PmenuSbar", { bg = c.panel })
hl("PmenuThumb", { bg = c.red })
hl("StatusLine", { fg = c.white, bg = c.panel })
hl("StatusLineNC", { fg = c.grey, bg = c.black })
hl("TabLine", { fg = c.grey, bg = c.panel })
hl("TabLineSel", { fg = c.black, bg = c.yellow, bold = true })
hl("TabLineFill", { bg = c.black })
hl("DiagnosticError", { fg = c.redlight })
hl("DiagnosticWarn", { fg = c.yellow })
hl("DiagnosticInfo", { fg = c.white })
hl("DiagnosticHint", { fg = c.grey })
hl("DiffAdd", { fg = c.yellow, bg = "#23200A" })
hl("DiffChange", { fg = c.white, bg = "#1A1A22" })
hl("DiffDelete", { fg = c.redlight, bg = c.redbg })
hl("DiffText", { fg = c.black, bg = c.yellow })
hl("User1", { fg = c.black, bg = c.yellow, bold = true })
hl("User2", { fg = c.white, bg = c.panel })
hl("User3", { fg = c.red, bg = c.panel, bold = true })
hl("User4", { fg = c.grey, bg = c.panel })

vim.api.nvim_create_autocmd("TextYankPost", {
  callback = function() vim.highlight.on_yank({ higroup = "IncSearch", timeout = 150 }) end,
})

-- statusline
local function st()
  return table.concat({
    "%#User1# 󰣇 SoMaro ",
    "%#User2# %f %m%r ",
    "%#User3# %y ",
    "%#User4# %{&fileencoding != '' ? &fileencoding : &encoding} ",
    "%=",
    "%#User2# %l:%c  %p%% ",
  }, "")
end
_G.SoMaroStatusline = st

o.statusline = "%!luaeval('SoMaroStatusline()')"

-- keymaps
local map = vim.keymap.set
map("n", "<Esc>", "<cmd>nohlsearch<CR>")
map("n", "<leader>w", "<cmd>write<CR>", { desc = "Save file" })
map("n", "<leader>q", "<cmd>quit<CR>", { desc = "Quit window" })
map("n", "<leader>Q", "<cmd>qa!<CR>", { desc = "Quit all" })
map("n", "<leader>e", "<cmd>Explore<CR>", { desc = "File explorer" })
map("n", "<leader>h", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })
map("n", "<leader>tt", "<cmd>terminal<CR>", { desc = "Open terminal" })
map("n", "<C-h>", "<C-w>h")
map("n", "<C-j>", "<C-w>j")
map("n", "<C-k>", "<C-w>k")
map("n", "<C-l>", "<C-w>l")
map("n", "<S-l>", "<cmd>bnext<CR>")
map("n", "<S-h>", "<cmd>bprevious<CR>")
map("t", "<Esc>", "<C-\\><C-n>")
map("v", "<A-j>", ":m '>+1<CR>gv=gv")
map("v", "<A-k>", ":m '<-2<CR>gv=gv")
