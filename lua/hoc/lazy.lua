local path = vim.fn.stdpath "data" .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(path) then
  local repository = "https://github.com/folke/lazy.nvim.git"
  local output = vim.fn.system { "git", "clone", "--filter=blob:none", "--branch=stable", repository, path }
  if vim.v.shell_error ~= 0 then
    error("Could not download lazy.nvim:\n" .. output)
  end
end
vim.opt.rtp:prepend(path)

require("lazy").setup("hoc.plugins", {
  change_detection = { notify = false },
  install = { colorscheme = { "kanagawa-wave" } },
  ui = { border = "none" },
})
