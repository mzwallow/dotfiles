local o = vim.o

o.number = true
o.relativenumber = true

-- Whitespace display
o.list = true
o.listchars = { tab = "  ", trail = "·", nbsp = "␣" }

-- Indentation (fallback when .editorconfig / ftplugin does not set these)
o.shiftwidth = 2
o.tabstop = 2
o.expandtab = true
o.softtabstop = -1

-- Display
o.cursorline = true
o.cursorcolumn = true
o.colorcolumn = "+1"
o.signcolumn = "yes"
o.termguicolors = true
o.wrap = false

-- Split window in bottom right
o.splitbelow = true
o.splitright = true

-- Scroll
o.scrolloff = 10

-- Search
o.ignorecase = true
o.smartcase = true

-- Preview substitutions live, as you type
o.inccommand = "split"

o.clipboard = "unnamedplus"
o.undofile = true
o.updatetime = 250
