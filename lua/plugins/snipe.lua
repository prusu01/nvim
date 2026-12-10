-- snipe.nvim: menu of open buffers, each gets a letter; press it to jump
-- in the menu: <letter> open, D close buffer, V / H open in split, Esc cancel
return {
	"leath-dub/snipe.nvim",
	opts = {
		sort = "last", -- most recently used first
		ui = { position = "center", text_align = "file-first" },
	},
	keys = {
		{ "<leader>b", function() require("snipe").open_buffer_menu() end, desc = "Snipe buffer menu" },
	},
}
