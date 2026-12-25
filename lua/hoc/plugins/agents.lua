-- What to write behind the place in the prompt.
local prompts = {
  { "Explain", "Explain what this does and why it is written this way." },
  { "Review", "Review this. Look for bugs, missing cases and unclear names. Do not change anything yet." },
  { "Simplify", "Make this simpler without changing what it does." },
  { "Test", "Write tests for this, in the style of the tests that are here already." },
  { "Document", "Write the documentation that is missing here. Keep it short." },
}

local function ask()
  local is_selection = vim.fn.mode() ~= "n"
  local first, last = vim.fn.line "v", vim.fn.line "."
  if is_selection then
    vim.cmd "normal! \27"
  end
  vim.ui.select(prompts, {
    prompt = "Ask the agent to",
    format_item = function(item)
      return item[1]
    end,
  }, function(choice)
    if not choice then
      return
    end
    vim.cmd(("%d,%dAbnormal add"):format(math.min(first, last), math.max(first, last)))
    if vim.w.abnormal_panel == "prompt" then
      local line = vim.api.nvim_buf_line_count(0)
      local text = vim.api.nvim_buf_get_lines(0, line - 1, line, false)[1]
      vim.api.nvim_buf_set_lines(0, line - 1, line, false, { text .. choice[2] })
      vim.cmd "startinsert!"
    end
  end)
end

local folder = vim.env.HOME .. "/Work/open-sources/abnormal.nvim"

return {
  {
    dir = folder,
    enabled = vim.uv.fs_stat(folder) ~= nil,
    cmd = "Abnormal",
    keys = {
      { "<leader>aa", "<Cmd>Abnormal<CR>", desc = "Open or leave the agents" },
      { "<leader>an", "<Cmd>Abnormal next<CR>", desc = "Next session that needs you" },
      { "<leader>as", ":Abnormal add<CR>", mode = { "n", "x" }, silent = true, desc = "Send this place" },
      { "<leader>af", "<Cmd>Abnormal add file<CR>", desc = "Send this file" },
      { "<leader>ad", "<Cmd>Abnormal add problems<CR>", desc = "Send the problems of this file" },
      { "<leader>ap", ask, mode = { "n", "x" }, desc = "Ready-made prompts" },
      { "<leader>jj", "<Cmd>Abnormal palette<CR>", desc = "Go to a session or an action" },
      { "<leader>jn", "<Cmd>Abnormal next<CR>", desc = "Next session that needs you" },
      { "<leader>jo", "<Cmd>Abnormal<CR>", desc = "Open or leave the workspace" },
    },
    opts = { permission = "ask" },
  },
}
