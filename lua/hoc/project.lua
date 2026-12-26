-- Settings of one project, in .nvim-config.lua of the folder Neovim starts in.
-- Neovim asks before it runs a file it has not seen, and again when the file has changed.
local path = vim.fs.joinpath(vim.fn.getcwd(), ".nvim-config.lua")
local source = vim.uv.fs_stat(path) and vim.secure.read(path)
if source then
  local run, failure = loadstring(source, "@" .. path)
  local ok = run ~= nil
  if run then
    ok, failure = pcall(run)
  end
  if not ok then
    vim.notify(failure, vim.log.levels.ERROR)
  end
elseif vim.fn.bufwinid(path) ~= -1 then
  -- You chose to view it. Neovim opens it next to an empty window and goes back to that one,
  -- but :trust takes the file under the cursor.
  vim.api.nvim_create_autocmd("VimEnter", {
    once = true,
    callback = function()
      vim.api.nvim_set_current_win(vim.fn.bufwinid(path))
      vim.cmd.only()
      -- Once noice.nvim shows messages. Before that, Neovim stops at a second one and waits for a key.
      vim.api.nvim_create_autocmd("User", {
        pattern = "VeryLazy",
        once = true,
        callback = vim.schedule_wrap(function()
          vim.notify "Read it, then :trust and start Neovim again to use it"
        end),
      })
    end,
  })
end
