-- Compact tab bar at the top: current file first, then recent files numbered like <leader>N.
--   " 󰢱 init.lua  1 󰢱 remap.lua  2  main.cpp "
-- Long names keep their start and extension: "lualine….lua".
-- Names shrink to fit the window; if tabs still don't fit, the oldest ones are left out.
-- Click a tab to open it. Order and numbers come from lua/try/recent.lua.
local recent = require("try.recent")

local M = {}

local MAX_NAME = 16 -- never longer than this
local MIN_NAME = 8  -- below this, drop a tab instead of shrinking names further

local function shorten(name, max)
	if vim.fn.strchars(name) <= max then return name end
	local stem, ext = name:match("^(.+)(%.[^.]+)$")
	if not stem then stem, ext = name, "" end
	local keep = max - vim.fn.strchars(ext) - 1
	if keep < 1 then return vim.fn.strcharpart(name, 0, max - 1) .. "…" end
	return vim.fn.strcharpart(stem, 0, keep) .. "…" .. ext
end

-- longest name length so that sum(min(len, L)) <= budget (short names give their spare room to long ones)
local function fair_limit(lengths, budget)
	local sorted = vim.deepcopy(lengths)
	table.sort(sorted)
	local left, n = budget, #sorted
	for i, len in ipairs(sorted) do
		local share = math.floor(left / (n - i + 1))
		if len > share then return math.min(share, MAX_NAME) end
		left = left - len
	end
	return MAX_NAME
end

-- highlight groups: tab background + color of the icon / number
local made = {}
local function hl(fg_group, sel)
	local base = sel and "TabLineSel" or "TabLine"
	if not fg_group then return base end
	local name = "RecentTab" .. (sel and "Sel" or "") .. "_" .. fg_group
	if not made[name] then
		local bg = vim.api.nvim_get_hl(0, { name = base, link = false }).bg
		local fg = vim.api.nvim_get_hl(0, { name = fg_group, link = false }).fg
		vim.api.nvim_set_hl(0, name, { fg = fg, bg = bg, bold = sel })
		made[name] = true
	end
	return name
end

local function icon_for(path)
	local ok, devicons = pcall(require, "nvim-web-devicons")
	if not ok then return "", nil end
	return devicons.get_icon(vim.fs.basename(path), nil, { default = true })
end

-- click handler: minwid = position in the bar (0 = current file)
function _G.RecentTabClick(n)
	if n > 0 then recent.open(n) end
end

function M.render()
	local current = vim.api.nvim_buf_get_name(0)
	local items = {}
	if vim.bo.buftype == "" and current ~= "" then
		table.insert(items, { n = 0, path = current })
	end
	for i, p in ipairs(vim.list_slice(recent.slots(), 1, recent.opts.count)) do
		table.insert(items, { n = i, path = p })
	end

	-- per tab: " N I name● " = name + 6 cells (current: no number, 2 fewer); modified adds 1
	local function overhead(it)
		local buf = vim.fn.bufnr(it.path)
		it.modified = buf ~= -1 and vim.bo[buf].modified
		return (it.n == 0 and 4 or 6) + (it.modified and 1 or 0)
	end

	-- drop the oldest tabs until the rest fit with names of at least MIN_NAME
	local limit
	while #items > 0 do
		local cost, lengths = 0, {}
		for _, it in ipairs(items) do
			cost = cost + overhead(it)
			table.insert(lengths, vim.fn.strchars(vim.fs.basename(it.path)))
		end
		limit = fair_limit(lengths, vim.o.columns - cost)
		if limit >= MIN_NAME or #items == 1 then break end
		table.remove(items)
	end

	local parts = {}
	for _, it in ipairs(items) do
		local sel = it.path == current
		local icon, icon_hl = icon_for(it.path)
		local name = shorten(vim.fs.basename(it.path), math.max(limit, 1)):gsub("%%", "%%%%")
		local s = "%" .. it.n .. "@v:lua.RecentTabClick@%#" .. hl(nil, sel) .. "# "
		if it.n > 0 then s = s .. "%#" .. hl("Number", sel) .. "#" .. it.n .. " " end
		s = s .. "%#" .. hl(icon_hl, sel) .. "#" .. icon .. "%#" .. hl(nil, sel) .. "# " .. name
		if it.modified then s = s .. "%#" .. hl("DiagnosticWarn", sel) .. "#●" end
		table.insert(parts, s .. "%#" .. hl(nil, sel) .. "# %X")
	end
	return table.concat(parts) .. "%#TabLineFill#"
end

function M.setup()
	vim.o.showtabline = 2
	vim.o.tabline = "%!v:lua.require'try.tabline'.render()"
	-- colorscheme changes reset highlight groups
	vim.api.nvim_create_autocmd("ColorScheme", { callback = function() made = {} end })
end

return M
