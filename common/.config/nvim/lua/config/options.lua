-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here
if vim.fn.executable("brew") == 1 then
  local brew_dir = vim.fn.system("brew --prefix"):gsub("\n", "")
  vim.g.python3_host_prog = brew_dir .. "/bin/python3"
  vim.g.python3_host_prog_pip = brew_dir .. "/bin/pip3"
end

-- LazyVim root dir detection
-- Each entry can be:
-- * the name of a detector function like `lsp` or `cwd`
-- * a pattern or array of patterns like `.git` or `lua`.
-- * a function with signature `function(buf) -> string|string[]`
-- vim.g.root_spec = { "lsp", { ".git", "lua" }, "cwd" }

vim.g.root_spec = { "cwd" }
vim.opt.backup = false
vim.opt.swapfile = false

-- LSP Server to use for Python.
-- Set to "basedpyright" to use basedpyright instead of pyright.
-- vim.g.lazyvim_python_lsp = "pyright"
-- Set to "ruff_lsp" to use the old LSP implementation version.
-- vim.g.lazyvim_python_ruff = "ruff"

vim.filetype.add({ extension = { svx = "markdown" } })
