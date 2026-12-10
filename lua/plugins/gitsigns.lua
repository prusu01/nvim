-- colored bar in the sign column for added / changed / deleted lines (git)
--   click the colored bar     show the change in a popup (old lines in red)
--   ]c / [c                    next / previous change
--   <leader>hp                 show the change in a popup
--   <leader>hi                 show old lines inline, right in the file
--   <leader>hs / <leader>hr    stage / undo (reset) this change
--   <leader>hb                 who changed this line (git blame)
--   <leader>hd                 side-by-side diff of the whole file
return {
	"lewis6991/gitsigns.nvim",
	event = { "BufReadPre", "BufNewFile" },
	opts = {
		on_attach = function(buf)
			local gs = require("gitsigns")
			local function map(mode, lhs, rhs, desc)
				vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = desc })
			end

			-- ]c / [c keep their built-in meaning inside :diff windows
			map("n", "]c", function()
				if vim.wo.diff then vim.cmd.normal({ "]c", bang = true }) else gs.nav_hunk("next") end
			end, "Next git change")
			map("n", "[c", function()
				if vim.wo.diff then vim.cmd.normal({ "[c", bang = true }) else gs.nav_hunk("prev") end
			end, "Previous git change")

			map("n", "<leader>hp", gs.preview_hunk, "Preview git change")
			map("n", "<leader>hi", gs.preview_hunk_inline, "Preview git change inline")
			map("n", "<leader>hs", gs.stage_hunk, "Stage git change")
			map("n", "<leader>hr", gs.reset_hunk, "Undo git change")
			map("v", "<leader>hs", function() gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, "Stage selected lines")
			map("v", "<leader>hr", function() gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, "Undo selected lines")
			map("n", "<leader>hb", function() gs.blame_line({ full = true }) end, "Git blame line")
			map("n", "<leader>hd", gs.diffthis, "Diff file against git")

			-- like VS Code: clicking the colored bar shows the change
			map("n", "<LeftMouse>", function()
				local pos = vim.fn.getmousepos()
				-- the sign column is the first 2 columns of the window
				if pos.winid ~= 0 and pos.wincol <= 2 and pos.line > 0 then
					vim.api.nvim_set_current_win(pos.winid)
					vim.api.nvim_win_set_cursor(0, { pos.line, 0 })
					gs.preview_hunk()
				else
					vim.api.nvim_feedkeys(vim.keycode("<LeftMouse>"), "n", false)
				end
			end, "Click: preview git change in sign column")
		end,
	},
}
