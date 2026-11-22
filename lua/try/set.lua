-- keep undo history on disk instead of swap/backup files
vim.opt.swapfile = false
vim.opt.backup = false
vim.opt.undodir = os.getenv("HOME") .. "/.vim/undodir"
vim.opt.undofile = true

-- create the undo directory if it doesn't exist yet
vim.fn.mkdir(vim.opt.undodir:get()[1], "p")
