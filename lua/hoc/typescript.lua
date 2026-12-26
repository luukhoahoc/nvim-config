-- Which TypeScript server a file gets, and where it starts: once for the whole workspace, not once for each package.
local M = {}

local lockfiles = { "pnpm-workspace.yaml", "pnpm-lock.yaml", "package-lock.json", "yarn.lock", "bun.lock", "bun.lockb" }

M.hints = {
  parameterNames = { enabled = "literals" },
  functionLikeReturnTypes = { enabled = true },
  enumMemberValues = { enabled = true },
}

-- The folder of the lockfile, else the repository, else the nearest package.
function M.root(buf)
  return vim.fs.root(buf, { lockfiles, ".git", { "tsconfig.json", "jsconfig.json", "package.json" } })
end

-- The server that TypeScript brings itself from version 7 on, when the workspace has such a version.
function M.own_server(root)
  local ok, major = pcall(function()
    local package = vim.fs.joinpath(root, "node_modules", "typescript", "package.json")
    return tonumber(vim.json.decode(table.concat(vim.fn.readfile(package), "\n")).version:match "^%d+")
  end)
  local program = ok and vim.fs.joinpath(root, "node_modules", ".bin", "tsc")
  if program and major >= 7 and vim.fn.executable(program) == 1 then
    return program
  end
end

return M
