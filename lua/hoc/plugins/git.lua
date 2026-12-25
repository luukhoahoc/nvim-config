-- mini.diff compares a file with what is staged of it.
local function can_compare()
  local data = require("mini.diff").get_buf_data(0)
  local has_old_text = data ~= nil and data.ref_text ~= nil
  if not has_old_text then
    vim.notify "Git does not know this file yet"
  end
  return has_old_text
end

local function hunks(action)
  return function()
    if not can_compare() then
      return
    end
    local first, last = vim.fn.line "v", vim.fn.line "."
    require("mini.diff").do_hunks(0, action, { line_start = math.min(first, last), line_end = math.max(first, last) })
    if vim.fn.mode() ~= "n" then
      vim.cmd "normal! \27"
    end
  end
end

return {
  {
    "nvim-mini/mini.nvim",
    keys = {
      { "<leader>gs", hunks "apply", mode = { "n", "x" }, desc = "Stage this change" },
      { "<leader>gr", hunks "reset", mode = { "n", "x" }, desc = "Undo this change" },
      {
        "<leader>gd",
        function()
          if can_compare() then
            require("mini.diff").toggle_overlay(0)
          end
        end,
        desc = "Show the old text",
      },
      {
        "<leader>gl",
        function()
          if require("hoc.git").has_file() then
            require("mini.extra").pickers.git_commits { path = vim.fn.expand "%:p" }
          end
        end,
        desc = "Commits of this file",
      },
      {
        "<leader>bd",
        function()
          require("mini.bufremove").delete()
        end,
        desc = "Close this file",
      },
      {
        "<leader>bo",
        function()
          local current = vim.api.nvim_get_current_buf()
          for _, item in ipairs(vim.fn.getbufinfo { buflisted = 1 }) do
            if item.bufnr ~= current then
              require("mini.bufremove").delete(item.bufnr)
            end
          end
        end,
        desc = "Close the other files",
      },
    },
  },
}
