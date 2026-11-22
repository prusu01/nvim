-- line numbers, relative to the cursor
vim.opt.nu = true
vim.opt.relativenumber = true

-- 4-space indentation, spaces instead of tabs
vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.smartindent = true

-- don't wrap long lines
vim.opt.wrap = false

-- keep undo history on disk instead of swap/backup files
local undodir = os.getenv("HOME") .. "/.vim/undodir"
vim.opt.swapfile = false
vim.opt.backup = false
vim.opt.undodir = undodir
vim.opt.undofile = true
vim.fn.mkdir(undodir, "p")

-- search: highlight all matches while typing (and after)
vim.opt.hlsearch = true
vim.opt.incsearch = true

-- full colors (needed for color schemes like rose-pine)
vim.opt.termguicolors = true

-- always keep 8 lines visible above and below the cursor
vim.opt.scrolloff = 8

-- always show the sign column so text doesn't shift when errors appear
vim.opt.signcolumn = "yes"

-- faster update time (ms)
vim.opt.updatetime = 50

-- vertical guide line at column 80
vim.opt.colorcolumn = "80"

-- briefly highlight yanked text (500 ms)
vim.api.nvim_create_autocmd("TextYankPost", {
	callback = function()
		vim.hl.on_yank({ timeout = 500 })
	end,
})
