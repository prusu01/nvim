-- file-name search where the prompt is a regex (live, via fd)
local function find_files_regex()
	local pickers = require('telescope.pickers')
	local finders = require('telescope.finders')
	local make_entry = require('telescope.make_entry')
	local conf = require('telescope.config').values
	local opts = { cwd = vim.uv.cwd() }

	pickers.new(opts, {
		prompt_title = 'Find files (regex on path)',
		finder = finders.new_job(function(prompt)
			if not prompt or prompt == '' then return nil end
			return { 'fd', '--type', 'f', '--hidden', '--no-ignore', '--exclude', '.git',
				'--full-path', '--color', 'never', '--', prompt }
		end, make_entry.gen_from_file(opts), nil, opts.cwd),
		previewer = conf.file_previewer(opts),
		sorter = require('telescope.sorters').highlighter_only(opts),
	}):find()
end

-- after opening a result, scroll so that line is near the top (scrolloff keeps a few lines above)
local function scroll_to_top_on_select(_, map)
	require('telescope.actions').select_default:enhance({
		post = function() vim.cmd('normal! zt') end,
	})
	return true
end

-- project symbols, keeping only ones defined inside the project
-- (drops libc / std / site-packages symbols the language server also knows about)
local function project_symbols()
	local client = vim.lsp.get_clients({ bufnr = 0 })[1]
	local root = (client and client.root_dir) or vim.uv.cwd()
	local opts = {
		file_ignore_patterns = { '/build/', '/%.venv/', '/venv/', '/node_modules/' },
		attach_mappings = scroll_to_top_on_select,
	}
	local default_maker = require('telescope.make_entry').gen_from_lsp_symbols(opts)
	opts.entry_maker = function(item)
		if not item.filename or not vim.startswith(item.filename, root .. '/') then
			return nil
		end
		return default_maker(item)
	end
	require('telescope.builtin').lsp_dynamic_workspace_symbols(opts)
end

return {
	'nvim-telescope/telescope.nvim',
	dependencies = {
		'nvim-lua/plenary.nvim',
		-- native fzf sorter: faster, and supports ^start end$ 'exact !exclude
		{ 'nvim-telescope/telescope-fzf-native.nvim', build = 'make' },
	},
	config = function()
		require('telescope').setup({})
		require('telescope').load_extension('fzf')
	end,
	keys = {
		{ '<leader>pf', function()
			require('telescope.builtin').find_files({ hidden = true, no_ignore = true, file_ignore_patterns = { "^.git/" } })
		end, desc = 'Find files' },
		{ '<leader>pr', find_files_regex, desc = 'Find files (regex)' },
		{ '<C-p>',      function() require('telescope.builtin').git_files() end,  desc = 'Git files' },
		-- symbols (functions, classes, variables) from the language server, like VS Code
		{ '<leader>po', function() require('telescope.builtin').lsp_document_symbols({ attach_mappings = scroll_to_top_on_select }) end, desc = 'Symbols in file (Ctrl-Shift-O)' },
		{ '<C-t>',      project_symbols, desc = 'Symbols in project (Ctrl-T)' },
		{ '<leader>ps', function()
			require('telescope.builtin').grep_string({ search = vim.fn.input('Grep (regex) > '), use_regex = true })
		end, desc = 'Grep (regex)' },
	},
}
