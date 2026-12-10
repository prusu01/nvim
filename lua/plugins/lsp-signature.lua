return {
	"ray-x/lsp_signature.nvim",
	event = "LspAttach",
	opts = {
		hint_enable = false,
		handler_opts = { border = "rounded" },
		-- Ctrl-k in insert mode: turn the auto popup off / on (stays that way until pressed again)
		toggle_key = "<C-k>",
		toggle_key_flip_floatwin_setting = true,
	},
}
