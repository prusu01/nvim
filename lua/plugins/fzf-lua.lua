-- real fzf (same search syntax and keys as Ctrl-T in the shell) in a floating popup

-- root of the git repo the current file is in (or the current folder if not in a repo)
local function git_root()
  return vim.fs.root(0, ".git") or vim.uv.cwd()
end

return {
  "ibhagwan/fzf-lua",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  cmd = "FzfLua",
  opts = {
    winopts = {
      height = 0.9,
      width = 0.9,
      preview = { layout = "flex", flip_columns = 120 }, -- preview below the list when the window is narrow
    },
    files = {
      -- every file in this folder and below, including hidden and git-ignored ones (only .git is skipped)
      cmd = "fd --type f --hidden --no-ignore --exclude .git --color never",
    },
    grep = {
      -- type a regex; add " -- *.py" (or "!*test*") after it to filter files by glob
      rg_glob = true,
    },
    git = {
      files = {
        -- files of the whole git repo: tracked + new untracked ones, without git-ignored files
        cmd = "git ls-files --cached --others --exclude-standard",
      },
    },
  },
  keys = {
    { "<C-p>",      function() require("fzf-lua").git_files() end, desc = "Find files in git repo" },
    { "<leader>pf", function() require("fzf-lua").files() end,     desc = "Find all files in this folder" },
    -- search text inside files (live, regex, smart case)
    { "<leader>ps", function() require("fzf-lua").live_grep({ cwd = git_root() }) end, desc = "Grep in git repo" },
    { "<leader>pS", function()
      require("fzf-lua").live_grep({
        rg_opts = "--hidden --no-ignore -g '!.git' --column --line-number --no-heading --color=always --smart-case --max-columns=4096 -e",
      })
    end, desc = "Grep all files in this folder" },
  },
}
