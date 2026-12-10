-- line numbers, relative to the cursor
vim.opt.nu = true
vim.opt.relativenumber = true

-- 4-space indentation, spaces instead of tabs
vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.smartindent = true

-- wrap long lines at word boundaries, keeping indentation
vim.opt.wrap = true
vim.opt.linebreak = true
vim.opt.breakindent = true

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

-- always keep 13 lines visible above and below the cursor
vim.opt.scrolloff = 13

-- near the end of the file, keep the cursor line around the middle of the screen
-- (normally the last line sticks to the bottom; this scrolls past the end instead)
vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
	callback = function()
		if vim.bo.buftype ~= "" then
			return
		end
		local half = math.floor(vim.api.nvim_win_get_height(0) / 2)
		local line = vim.fn.line(".")
		if vim.fn.line("$") - line >= half then
			return
		end
		local view = vim.fn.winsaveview()
		local top = math.max(1, line - half)
		if view.topline < top then
			view.topline = top
			vim.fn.winrestview(view)
		end
	end,
})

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

-- one line at the bottom: the status bar (lualine) only.
-- The command line appears only while typing : / ?, and messages pop up briefly
-- in the corner (Neovim 0.12's new message UI; g< shows the last ones, :messages all).
vim.opt.cmdheight = 0
vim.opt.laststatus = 3          -- one status bar for all splits
vim.opt.showmode = false        -- the status bar shows the mode
vim.opt.showcmdloc = "statusline" -- pending keys (e.g. "2d") go in the status bar
require("vim._core.ui2").enable({ msg = { targets = "msg" } })
