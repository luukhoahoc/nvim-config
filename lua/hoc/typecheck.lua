-- Checks the types of the package of this file, and puts the errors into the quickfix list.
local M = {}

local function command_for(root)
  local ok, package = pcall(function()
    return vim.json.decode(table.concat(vim.fn.readfile(root .. "/package.json"), "\n"))
  end)
  if ok and package.scripts and package.scripts.typecheck then
    return { "node", "--run", "typecheck" }
  end
  local own = vim.fs.find("node_modules/.bin/tsc", { path = root, upward = true })[1]
  if own then
    return { own, "--noEmit", "--pretty", "false" }
  end
end

function M.run()
  local root = vim.fs.root(0, "tsconfig.json")
  if not root then
    vim.notify "There is no tsconfig.json above this file"
    return
  end
  local command = command_for(root)
  if not command then
    vim.notify "TypeScript is not installed in this project"
    return
  end
  local name = vim.fs.basename(root)
  vim.notify("Checking the types of " .. name)
  vim.system(command, { cwd = root, text = true }, vim.schedule_wrap(function(result)
    local errors = {}
    for line in vim.gsplit(result.stdout .. result.stderr, "\n", { trimempty = true }) do
      local path, row, column, text = line:match "^(.-)%((%d+),(%d+)%): error (.+)$"
      if path then
        local full_path = vim.startswith(path, "/") and path or vim.fs.joinpath(root, path)
        errors[#errors + 1] = { filename = vim.fs.normalize(full_path), lnum = tonumber(row), col = tonumber(column), text = text, type = "E" }
      end
    end
    vim.fn.setqflist({}, " ", { title = "Types of " .. name, items = errors })
    if #errors > 0 then
      vim.notify(("%d type errors in %s"):format(#errors, name), vim.log.levels.WARN)
      vim.cmd "Trouble qflist open"
    elseif result.code == 0 then
      vim.notify("The types of " .. name .. " are right")
    else
      vim.notify(vim.trim(result.stdout .. result.stderr), vim.log.levels.ERROR)
    end
  end))
end

return M
