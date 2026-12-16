-- Recent files: <leader>1..9 to jump, <C-e> for the full list, <leader>q to close the current file.
-- The bar at the top is drawn by lua/try/tabline.lua.
--
-- Two numbering modes (change M.opts.order below):
--   "opened": the bar shows your 5 most recently used files, kept in the order you
--             first opened them, numbered 1-5 left to right. Positions stay put like
--             tabs; the current file is highlighted.
--   "mru":    the current file is shown first (highlighted, no number), then the files
--             you used before it: 1 = previous file, 2 = the one before that, ...
--             Numbers change every time you switch.
local M = {}

M.opts = {
	order = "mru", -- "opened" or "mru"
	count = 5,        -- files shown in the bar
}

-- files entered this session, most recent first
-- (buffer "lastused" only has 1-second resolution, so keep our own order)
M.mru = {}
-- when each file was first opened this session (for "opened" order)
M.first_seen = {}
local seq = 0

local function touch(path)
	for i, p in ipairs(M.mru) do
		if p == path then table.remove(M.mru, i) break end
	end
	table.insert(M.mru, 1, path)
	if not M.first_seen[path] then
		seq = seq + 1
		M.first_seen[path] = seq
	end
end

local function cwd_prefix()
	return vim.uv.cwd() .. "/"
end

-- files open in this session (most recent first); the current file is left out.
-- with_old: also add files from past sessions in this project (:oldfiles), for the <C-e> list only.
function M.list(max, with_old)
	max = max or 50
	local current = vim.api.nvim_buf_get_name(0)
	local seen, out = { [current] = true }, {}

	local function add(path)
		if #out < max and path ~= "" and not seen[path] then
			seen[path] = true
			table.insert(out, path)
		end
	end

	for _, path in ipairs(M.mru) do
		if vim.fn.buflisted(vim.fn.bufnr(path)) == 1 then add(path) end
	end
	if with_old then
		for _, path in ipairs(vim.v.oldfiles) do
			path = vim.fs.normalize(path)
			if vim.startswith(path, cwd_prefix()) and vim.uv.fs_stat(path) then add(path) end
		end
	end
	return out
end

-- the numbered files: slots[n] is what <leader>n opens
function M.slots()
	if M.opts.order == "mru" then
		return M.list(9)
	end
	-- "opened": current file + most recently used others, sorted by first-open time
	local current = vim.api.nvim_buf_get_name(0)
	local files = M.list(M.opts.count - 1)
	if vim.bo.buftype == "" and current ~= "" then
		table.insert(files, 1, current)
	end
	local rank = {}
	for i, p in ipairs(files) do
		-- files only known from past sessions go first, in recency order
		rank[p] = M.first_seen[p] or (i - 1000)
	end
	table.sort(files, function(a, b) return rank[a] < rank[b] end)
	return files
end

function M.open(n)
	local path = M.slots()[n]
	if not path then
		vim.notify("No recent file #" .. n, vim.log.levels.WARN)
	elseif path ~= vim.api.nvim_buf_get_name(0) then
		vim.cmd.edit(vim.fn.fnameescape(path))
	end
end

-- close the current file (its tab) and show the previous one; the window stays open
function M.close()
	local buf = vim.api.nvim_get_current_buf()
	if vim.bo[buf].modified then
		vim.notify("Unsaved changes: save with <leader>w first (or :bd! to discard)", vim.log.levels.WARN)
		return
	end
	local prev = M.list(1)[1]
	if prev then
		vim.cmd.edit(vim.fn.fnameescape(prev))
	else
		vim.cmd.enew()
	end
	if vim.api.nvim_buf_is_valid(buf) and buf ~= vim.api.nvim_get_current_buf() then
		vim.cmd.bdelete(buf)
	end
end

function M.pick()
	local pickers = require("telescope.pickers")
	local finders = require("telescope.finders")
	local conf = require("telescope.config").values
	local prefix = cwd_prefix()

	-- show the same number as the bar / <leader>N
	local number = {}
	for i, p in ipairs(M.slots()) do number[p] = i end

	pickers.new({}, {
		prompt_title = "Recent files (<leader>N opens #N)",
		finder = finders.new_table({
			results = M.list(100, true), -- open files first, then files from past sessions
			entry_maker = function(path)
				local rel = path:sub(#prefix + 1)
				local label = number[path] and number[path] <= 9 and tostring(number[path]) or " "
				return { value = path, filename = path, ordinal = rel, display = label .. "  " .. rel }
			end,
		}),
		sorter = conf.generic_sorter({}),
		previewer = conf.file_previewer({}),
	}):find()
end

function M.setup()
	vim.api.nvim_create_autocmd("BufEnter", {
		group = vim.api.nvim_create_augroup("RecentFiles", { clear = true }),
		callback = function(ev)
			local name = vim.api.nvim_buf_get_name(ev.buf)
			if vim.bo[ev.buf].buftype == "" and name ~= "" then touch(name) end
		end,
	})

	for i = 1, 9 do
		vim.keymap.set("n", "<leader>" .. i, function() M.open(i) end, { desc = "Recent file " .. i })
	end
	vim.keymap.set("n", "<C-e>", M.pick, { desc = "Recent files" })
	vim.keymap.set("n", "<leader>q", M.close, { desc = "Close current file (tab)" })
end

return M
