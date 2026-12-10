-- the bar at the top: current file first, then recent files numbered like <leader>N
-- (order and numbers come from lua/try/recent.lua)
local MAX_NAME = 16 -- longer names become "beginn….ext"
local MIN_NAME = 10  -- below this names get unreadable; narrow screens show fewer tabs instead
local SLOTS = 6     -- current file + 5 recent

-- shrink names on narrow screens so all tabs fit (each tab adds ~12 cells: number, icon, padding)
local function max_name()
	return math.max(MIN_NAME, math.min(MAX_NAME, math.floor(vim.o.columns / SLOTS) - 12))
end

local function shorten(name)
	local max = max_name()
	if vim.fn.strchars(name) <= max then return name end
	local stem, ext = name:match("^(.+)(%.[^.]+)$")
	if not stem then stem, ext = name, "" end
	local keep = max - vim.fn.strchars(ext) - 1
	return vim.fn.strcharpart(stem, 0, math.max(keep, 1)) .. "…" .. ext
end

return {
	"akinsho/bufferline.nvim",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	lazy = false,
	opts = {
		options = {
			-- only the current file and the bar's numbered recent files
			custom_filter = function(buf)
				local path = vim.api.nvim_buf_get_name(buf)
				return require("try.recent").rank(path) ~= nil
			end,
			sort_by = function(a, b)
				local recent = require("try.recent")
				return (recent.rank(a.path) or 99) < (recent.rank(b.path) or 99)
			end,
			numbers = function(opts)
				local n = require("try.recent").rank(vim.api.nvim_buf_get_name(opts.id))
				return (n and n > 0) and tostring(n) or ""
			end,
			name_formatter = function(buf) return shorten(buf.name) end,
			max_name_length = MAX_NAME + 2, -- never let bufferline cut the name itself
			truncate_names = false,
			tab_size = 0, -- tabs only as wide as their name (fits more on screen)
			separator_style = "slant",
			show_buffer_close_icons = false,
			show_close_icon = false,
			always_show_bufferline = true,
			diagnostics = "nvim_lsp", -- error/warning count next to the name
			offsets = { { filetype = "NvimTree", text = "Files", separator = true } },
		},
	},
}
