vim.g.mapleader = " "

-- open the file explorer (netrw)
vim.keymap.set("n", "<leader>pv", vim.cmd.Ex)

-- clear search highlight with Esc
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>")

-- move selected lines up/down in visual mode (and re-indent them)
vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv")
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv")

-- join lines but keep the cursor where it is
vim.keymap.set("n", "J", "mzJ`z")

-- keep the cursor centered when jumping half pages and through search results
vim.keymap.set("n", "<C-d>", "<C-d>zz")
vim.keymap.set("n", "<C-u>", "<C-u>zz")
vim.keymap.set("n", "n", "nzzzv")
vim.keymap.set("n", "N", "Nzzzv")

-- paste over a selection without losing what you copied
vim.keymap.set("x", "<leader>p", [["_dP]])

-- copy to the system clipboard
vim.keymap.set({ "n", "v" }, "<leader>y", [["+y]])
vim.keymap.set("n", "<leader>Y", [["+Y]])

-- delete without overwriting what you copied
vim.keymap.set({ "n", "v" }, "<leader>d", [["_d]])

-- Ctrl-c behaves exactly like Esc in insert mode
vim.keymap.set("i", "<C-c>", "<Esc>")

-- disable Q (Ex mode)
vim.keymap.set("n", "Q", "<nop>")

-- format the file with the language server
vim.keymap.set("n", "<leader>f", vim.lsp.buf.format)

-- jump through the quickfix list / location list
vim.keymap.set("n", "<C-k>", "<cmd>cnext<CR>zz")
vim.keymap.set("n", "<C-j>", "<cmd>cprev<CR>zz")
vim.keymap.set("n", "<leader>k", "<cmd>lnext<CR>zz")
vim.keymap.set("n", "<leader>j", "<cmd>lprev<CR>zz")

-- replace the word under the cursor everywhere in the file
vim.keymap.set("n", "<leader>s", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]])

-- make the current file executable
vim.keymap.set("n", "<leader>x", "<cmd>!chmod +x %<CR>", { silent = true })

-- re-run (source) the current file, handy while editing your config
vim.keymap.set("n", "<leader><leader>", function()
	vim.cmd("so")
end)
