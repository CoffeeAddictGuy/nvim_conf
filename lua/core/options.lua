local opt = vim.opt

--Общие
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.termguicolors = true
opt.signcolumn = "yes"
opt.updatetime = 300
opt.timeoutlen = 500

-- Отступы, табы
opt.expandtab = true
opt.shiftwidth = 2
opt.tabstop = 2
opt.smartindent = true
opt.autoindent = true

-- Поиск
opt.ignorecase = true
opt.smartcase = true

-- Скролл / отображение
opt.scrolloff = 8
opt.sidescrolloff = 8

-- Буфер обмена
opt.clipboard = "unnamedplus"

-- Разделение окон
opt.splitbelow = true
opt.splitright = true
