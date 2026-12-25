-- Runs this file, or the selected lines, in a terminal below.
local M = {}

local programs = {
  go = { "go", "run" },
  javascript = { "bun", "run" },
  javascriptreact = { "bun", "run" },
  lua = { "nvim", "-l" },
  python = { "python3" },
  sh = { "bash" },
  typescript = { "bun", "run" },
  typescriptreact = { "bun", "run" },
}

-- Reads from a file with the same name that ends in .in, when there is one.
local function cpp_command(path)
  local program, input = vim.fn.tempname(), vim.fn.fnamemodify(path, ":r") .. ".in"
  local build = ("g++ -std=c++17 -Wall %s -o %s && "):format(vim.fn.shellescape(path), program)
  local has_input = vim.uv.fs_stat(input) ~= nil
  return { "sh", "-c", build .. program .. (has_input and " < " .. vim.fn.shellescape(input) or "") }
end

local function selected_lines()
  local lines = vim.fn.getregion(vim.fn.getpos "v", vim.fn.getpos ".", { type = vim.fn.mode() })
  vim.cmd "normal! \27"
  return lines
end

function M.run()
  local filetype, path = vim.bo.filetype, vim.fn.expand "%:p"
  if not programs[filetype] and filetype ~= "cpp" then
    vim.notify("There is no program to run " .. (filetype == "" and "this" or filetype))
    return
  end
  if vim.fn.mode() ~= "n" then
    path = vim.fn.tempname() .. "." .. vim.fn.expand "%:e"
    vim.fn.writefile(selected_lines(), path)
  else
    vim.cmd "silent update"
  end
  local command = filetype == "cpp" and cpp_command(path) or vim.list_extend(vim.list_slice(programs[filetype]), { path })
  require("hoc.terminal").run(command)
end

return M
