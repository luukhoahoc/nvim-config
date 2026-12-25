vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

for _, provider in ipairs { "node", "perl", "python3", "ruby" } do
  vim.g["loaded_" .. provider .. "_provider"] = 0
end

local opt = vim.opt

-- Editing
opt.autowrite = true
opt.clipboard = vim.env.SSH_TTY and "" or "unnamedplus"
opt.confirm = true
opt.expandtab = true
opt.shiftround = true
opt.shiftwidth = 2
opt.smartindent = true
opt.tabstop = 2
opt.undofile = true
opt.virtualedit = "block"

-- Searching
opt.grepprg = "rg --vimgrep"
opt.ignorecase = true
opt.smartcase = true

-- Screen
opt.cursorline = true
opt.fillchars = { diff = "╱", eob = " ", vert = " ", horiz = " ", fold = " " }
opt.laststatus = 3
opt.linebreak = true
opt.number = true
opt.pumheight = 10
opt.relativenumber = true
opt.scrolloff = 4
opt.shortmess:append { I = true, W = true, c = true }
opt.showmode = false
opt.showtabline = 0
opt.sidescrolloff = 8
opt.signcolumn = "yes"
opt.smoothscroll = true
opt.splitbelow = true
opt.splitkeep = "screen"
opt.splitright = true
opt.termguicolors = true
opt.winborder = "none"
opt.wrap = false

-- Folds follow the syntax and start open.
opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
opt.foldlevel = 99
opt.foldmethod = "expr"
opt.foldtext = ""

-- How long to wait: for the rest of a mapping, and before CursorHold.
opt.timeoutlen = 300
opt.updatetime = 200

vim.diagnostic.config {
  severity_sort = true,
  virtual_text = { spacing = 4, source = "if_many", prefix = "●" },
}

vim.filetype.add {
  extension = { mdx = "markdown", pcss = "css" },
  pattern = { ["%.env%..*"] = "env" },
}
