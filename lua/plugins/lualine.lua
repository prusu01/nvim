-- status bar at the bottom (the only bottom line: cmdheight = 0, see lua/try/set.lua)
-- left:  mode | git branch, changes | errors/warnings | file path
-- right: macro recording | pending keys | search count | file type | % | line:col

-- with cmdheight = 0 Neovim can't show "recording @q", so show it here
local function macro()
	local reg = vim.fn.reg_recording()
	return reg ~= "" and ("recording @" .. reg) or ""
end

return {
	"nvim-lualine/lualine.nvim",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	lazy = false,
	config = function()
		require("lualine").setup({
			options = {
				theme = "auto", -- follows the color scheme (rose-pine)
				globalstatus = true,
				component_separators = "",
				section_separators = { left = "", right = "" },
			},
			sections = {
				lualine_a = { "mode" },
				lualine_b = { "branch", "diff", "diagnostics" },
				lualine_c = { { "filename", path = 1, symbols = { modified = "●", readonly = "", unnamed = "[No Name]" } } },
				lualine_x = {
					{ macro, color = "WarningMsg" },
					"%S", -- pending keys ('showcmd')
					"searchcount",
					"filetype",
				},
				lualine_y = { "progress" },
				lualine_z = { "location" },
			},
		})
		-- redraw the bar right away when a macro starts / stops
		vim.api.nvim_create_autocmd({ "RecordingEnter", "RecordingLeave" }, {
			callback = function() vim.schedule(require("lualine").refresh) end,
		})
	end,
}
