return {
	"nvim-tree/nvim-tree.lua",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	lazy = false,
	init = function()
		-- nvim-tree replaces netrw (recommended by its docs)
		vim.g.loaded_netrw = 1
		vim.g.loaded_netrwPlugin = 1
	end,
	keys = {
		{ "<leader>pv", "<cmd>NvimTreeFindFileToggle<CR>", desc = "File tree (at current file)" },
	},
	opts = {
		view = { width = 35 },
		renderer = { group_empty = true },
		filters = { dotfiles = false },
		update_focused_file = { enable = true },
		-- close the tree when a file is opened from it
		actions = { open_file = { quit_on_open = true } },
		on_attach = function(bufnr)
			local api = require("nvim-tree.api")
			api.config.mappings.default_on_attach(bufnr)

			-- / : close the tree and fuzzy-search files from the tree's root
			vim.keymap.set("n", "/", function()
				local root = api.tree.get_nodes().absolute_path
				api.tree.close()
				require("telescope.builtin").find_files({
					cwd = root,
					hidden = true,
					no_ignore = true,
					file_ignore_patterns = { "^.git/" },
				})
			end, { buffer = bufnr, nowait = true, desc = "nvim-tree: search files" })
		end,
	},
}
