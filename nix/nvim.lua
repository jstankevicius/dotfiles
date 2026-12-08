vim.g.mapleader = '\\'  -- Set leader key to backslash
vim.keymap.set("n", "]b", ":bnext<CR>", { silent = true })
vim.keymap.set("n", "[b", ":bprevious<CR>", { silent = true })
vim.keymap.set("n", "<Tab>", ":tabn<CR>", { silent = true })
vim.keymap.set("n", "<S-Tab>", ":tabn<CR>", { silent = true })

-- Set colorscheme and background
vim.cmd [[set background=light]]
vim.cmd [[set termguicolors]]

-- Disable sign column, swap file, and search highlighting
vim.opt.signcolumn = 'no'
vim.opt.swapfile = false
vim.opt.hlsearch = false

-- Set column width for line wrapping and other formatting options
vim.opt.cc = '80'
vim.opt.cursorline = true
vim.opt.scrolloff = 10
vim.opt.splitright = true

-- Tab and indentation settings
vim.opt.shiftwidth = 4
vim.opt.smarttab = true
vim.opt.tabstop = 8
vim.opt.softtabstop = 0
vim.opt.expandtab = true

-- Search settings
vim.cmd [[set ignorecase]]

-- Highlight extra whitespace
vim.cmd [[highlight ExtraWhitespace ctermbg=red guibg=red]]
vim.cmd [[match ExtraWhitespace /\s\+$/]]

vim.cmd [[set grepprg=ag\ --vimgrep\ $* |set grepformat=%f:%l:%c:%m]]

-- Fzf
vim.keymap.set("n", "<C-f>", ":FzfLua files<CR>")
vim.keymap.set("n", "<C-s>", ":FzfLua grep<CR><CR>")
