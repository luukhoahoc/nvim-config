-- The few things git is asked for outside of lazygit.
local M = {}

local function git(arguments, callback, input)
  local folder = vim.fs.dirname(vim.api.nvim_buf_get_name(0))
  if vim.bo.buftype ~= "" or not vim.uv.fs_stat(folder) then
    folder = vim.fn.getcwd()
  end
  local command = vim.list_extend({ "git", "-C", folder }, arguments)
  vim.system(command, { text = true, stdin = input }, vim.schedule_wrap(function(result)
    if result.code == 0 then
      callback(result.stdout)
    else
      vim.notify(vim.trim(result.stderr), vim.log.levels.ERROR)
    end
  end))
end

function M.has_file()
  local is_in_repository = vim.bo.buftype == "" and vim.api.nvim_buf_get_name(0) ~= "" and vim.fs.root(0, ".git") ~= nil
  if not is_in_repository then
    vim.notify "This is not a file in a git repository"
  end
  return is_in_repository
end

function M.switch_branch()
  local format = "--format=%(refname)%09%(committerdate:relative)%09%(symref)"
  git({ "for-each-ref", "--sort=-committerdate", format, "refs/heads", "refs/remotes" }, function(output)
    local branches, seen = {}, {}
    for line in vim.gsplit(output, "\n", { trimempty = true }) do
      local ref, age, target = unpack(vim.split(line, "\t"))
      local name = ref:match "^refs/heads/(.+)$" or ref:match "^refs/remotes/[^/]+/(.+)$"
      if target == "" and not seen[name] then
        seen[name] = true
        branches[#branches + 1] = { name = name, age = age }
      end
    end
    vim.ui.select(branches, {
      prompt = "Switch to",
      format_item = function(branch)
        return branch.name .. "  " .. branch.age
      end,
    }, function(branch)
      if branch then
        git({ "switch", branch.name }, function()
          vim.cmd.checktime()
          vim.api.nvim_exec_autocmds("User", { pattern = "HocBranch" })
          vim.notify("On " .. branch.name)
        end)
      end
    end)
  end)
end

function M.changed_files()
  git({ "rev-parse", "--show-toplevel" }, function(top)
    local root = vim.trim(top)
    git({ "status", "--porcelain", "--untracked-files=all", "--no-renames", "-z" }, function(output)
      local items = {}
      for line in vim.gsplit(output, "\0", { trimempty = true }) do
        local path = line:sub(4)
        items[#items + 1] = { text = line:sub(1, 2) .. "  " .. path, path = vim.fs.joinpath(root, path) }
      end
      if #items == 0 then
        vim.notify "No changed files"
        return
      end
      require("mini.pick").start { source = { name = "Changed files", items = items } }
    end)
  end)
end

function M.blame()
  if not M.has_file() then
    return
  end
  local line = vim.fn.line "."
  local text = table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), "\n") .. "\n"
  local range = ("%d,%d"):format(line, line)
  git({ "blame", "--porcelain", "-L", range, "--contents", "-", "--", vim.fn.expand "%:p" }, function(output)
    local commit = output:match "^%x+"
    if commit:match "^0+$" then
      vim.notify "Not committed yet"
      return
    end
    git({ "show", "--no-patch", "--date=short", "--format=%h  %an  %ad  %s", commit }, function(summary)
      vim.notify(vim.trim(summary))
    end)
  end, text)
end

return M
