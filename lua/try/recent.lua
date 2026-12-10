-- Recent files: <leader>1..9 to jump, <C-e> for the full list.
-- The bar at the top is drawn by bufferline (lua/plugins/bufferline.lua) using M.rank().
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

-- files used this session (most recent first), then files from past sessions (:oldfiles).
-- The current file is left out.
function M.list(max)
	max = max or 50
	local current = vim.api.nvim_buf_get_name(0)
	local seen, out = { [current] = true }, {}

	local function add(path)
		if #out < max and path ~= "" and not seen[path]
			and vim.startswith(path, cwd_prefix()) and vim.uv.fs_stat(path) then
			seen[path] = true
			table.insert(out, path)
		end
	end

	for _, path in ipairs(M.mru) do
		if vim.fn.buflisted(vim.fn.bufnr(path)) == 1 then add(path) end
	end
	for _, path in ipairs(vim.v.oldfiles) do add(vim.fs.normalize(path)) end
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

-- for the bar (lua/plugins/bufferline.lua): 0 = current file, N = <leader>N, nil = not shown
function M.rank(path)
	if path == vim.api.nvim_buf_get_name(0) then return 0 end
	for i, p in ipairs(M.slots()) do
		if i > M.opts.count then break end
		if p == path then return i end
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
			results = M.list(),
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
end

return M
