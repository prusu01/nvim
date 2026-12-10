return{
	"nvim-treesitter/nvim-treesitter",
	branch = "main",
	lazy = false,
	build = ":TSUpdate",
	config = function()
		-- Prime's ensure_installed ("help" is now called "vimdoc")
		require("nvim-treesitter").install({ "vimdoc", "c", "cpp", "python", "lua", "markdown", "markdown_inline" })

		vim.api.nvim_create_autocmd("FileType", {
			callback = function(args)
				local lang = vim.treesitter.language.get_lang(args.match)
				if not lang then return end

				-- auto_install = true: install a missing parser when you open that filetype
				local available = require("nvim-treesitter").get_available()
				if vim.tbl_contains(available, lang)
					and not vim.tbl_contains(require("nvim-treesitter").get_installed(), lang) then
					require("nvim-treesitter").install(lang)
				end

				-- highlight = { enable = true } (no vim regex highlighting)
				pcall(vim.treesitter.start, args.buf)
			end,
		})
	end,
}
