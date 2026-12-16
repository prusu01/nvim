return {
	"neovim/nvim-lspconfig",
	event = { "BufReadPre", "BufNewFile" },
	dependencies = {
		-- installs language servers (:Mason)
		"mason-org/mason.nvim",
		"mason-org/mason-lspconfig.nvim",

		-- autocompletion
		"hrsh7th/nvim-cmp",
		"hrsh7th/cmp-nvim-lsp",
		"hrsh7th/cmp-buffer",
		"hrsh7th/cmp-path",
		"L3MON4D3/LuaSnip",
		"saadparwaiz1/cmp_luasnip",
	},
	config = function()
		require("mason").setup()

		-- tell every server that we support nvim-cmp completion
		vim.lsp.config("*", {
			capabilities = require("cmp_nvim_lsp").default_capabilities(),
		})

		-- stop lua_ls complaining about the global `vim`
		vim.lsp.config("lua_ls", {
			settings = { Lua = { diagnostics = { globals = { "vim" } } } },
		})

		-- make pyright push diagnostics; pull mode races on startup and can leave errors hidden
		vim.lsp.config("pyright", {
			before_init = function(params)
				params.capabilities.textDocument.diagnostic = nil
			end,
		})

		-- ruff: formatting only, no lint warnings (pyright's diagnostics are enough)
		vim.lsp.config("ruff", {
			init_options = { settings = { lint = { enable = false } } },
		})

		-- clangd: let it ask cross-compilers (e.g. Zephyr SDK's arm-zephyr-eabi-gcc) for their
		-- system headers, otherwise stdio.h etc. are "not found" in embedded projects
		vim.lsp.config("clangd", {
			cmd = { "clangd", "--query-driver=**/zephyr-sdk-*/gnu/*/bin/*-gcc,**/zephyr-sdk-*/gnu/*/bin/*-g++" },
		})

		-- leave hover docs to pyright (ruff's are bare)
		vim.api.nvim_create_autocmd("LspAttach", {
			callback = function(ev)
				local client = vim.lsp.get_client_by_id(ev.data.client_id)
				if client and client.name == "ruff" then
					client.server_capabilities.hoverProvider = false
				end
			end,
		})

		-- installs these servers and enables them automatically
		-- clangd = C and C++, pyright = Python types, ruff = Python format/lint, lua_ls = Lua
		require("mason-lspconfig").setup({
			ensure_installed = { "clangd", "pyright", "lua_ls", "ruff" },
		})

		-- completion (same keys as Prime)
		local cmp = require("cmp")
		cmp.setup({
			snippet = {
				expand = function(args) require("luasnip").lsp_expand(args.body) end,
			},
			mapping = cmp.mapping.preset.insert({
				-- VS Code style
				["<Up>"] = cmp.mapping.select_prev_item({ behavior = cmp.SelectBehavior.Select }),
				["<Down>"] = cmp.mapping.select_next_item({ behavior = cmp.SelectBehavior.Select }),
				["<CR>"] = cmp.mapping.confirm({ select = true }),
				["<C-Space>"] = cmp.mapping.complete(),
				-- free Ctrl-e for Harpoon (the preset uses it to close the menu; Esc does that)
				["<C-e>"] = cmp.config.disable,
				["<Esc>"] = cmp.mapping(function(fallback)
					if cmp.visible() then cmp.close() else fallback() end -- close, keep what Tab inserted
				end, { "i" }),

				-- Tab / Shift-Tab: cycle through suggestions, writing the highlighted one into the
				-- text (Enter accepts it fully, typing anything else just keeps it).
				-- With no menu open they jump between argument placeholders instead.
				["<Tab>"] = cmp.mapping(function(fallback)
					local ls = require("luasnip")
					if cmp.visible() then
						cmp.select_next_item({ behavior = cmp.SelectBehavior.Insert })
					elseif ls.locally_jumpable(1) then
						ls.jump(1)
					else
						fallback()
					end
				end, { "i", "s" }),
				["<S-Tab>"] = cmp.mapping(function(fallback)
					local ls = require("luasnip")
					if cmp.visible() then
						cmp.select_prev_item({ behavior = cmp.SelectBehavior.Insert })
					elseif ls.locally_jumpable(-1) then
						ls.jump(-1)
					else
						fallback()
					end
				end, { "i", "s" }),
			}),
			sources = cmp.config.sources({
				{ name = "nvim_lsp" },
				{ name = "luasnip" },
			}, {
				{ name = "buffer" },
				{ name = "path" },
			}),
		})

		-- format on save, if a language server attached to the file can format
		-- (checked at save time: some servers, like ruff, announce formatting after attaching)
		vim.api.nvim_create_autocmd("BufWritePre", {
			group = vim.api.nvim_create_augroup("FormatOnSave", { clear = true }),
			callback = function(args)
				if #vim.lsp.get_clients({ bufnr = args.buf, method = "textDocument/formatting" }) > 0 then
					vim.lsp.buf.format({ bufnr = args.buf, timeout_ms = 2000 })
				end
			end,
		})

		-- show errors inline
		vim.diagnostic.config({ virtual_text = true })

		-- Prime's LSP keymaps, only active in buffers with a language server
		vim.api.nvim_create_autocmd("LspAttach", {
			callback = function(ev)
				local opts = { buffer = ev.buf }

				vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
				vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
				vim.keymap.set("n", "<leader>vws", vim.lsp.buf.workspace_symbol, opts)
				vim.keymap.set("n", "<leader>vd", vim.diagnostic.open_float, opts)
				vim.keymap.set("n", "[d", function() vim.diagnostic.jump({ count = -1, float = true }) end, opts)
				vim.keymap.set("n", "]d", function() vim.diagnostic.jump({ count = 1, float = true }) end, opts)
				vim.keymap.set("n", "<leader>vca", vim.lsp.buf.code_action, opts)
				vim.keymap.set("n", "<leader>vrr", vim.lsp.buf.references, opts)
				vim.keymap.set("n", "<leader>vrn", vim.lsp.buf.rename, opts)
				vim.keymap.set("i", "<C-h>", vim.lsp.buf.signature_help, opts)

				-- toggle inlay hints (parameter names, deduced types) on/off
				vim.keymap.set("n", "<leader>vh", function()
					vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = 0 }), { bufnr = 0 })
				end, opts)
			end,
		})
	end,
}
