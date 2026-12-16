-- Syntax highlighting for *.log files (levels, dates, IPs, URLs, paths, numbers)
return {
  "fei6409/log-highlight.nvim",
  event = { "BufReadPre", "BufNewFile" },
  opts = {
    extension = "log",
    pattern = { ".*/logs?/.*" }, -- any file inside a log/ or logs/ folder
  },
}
