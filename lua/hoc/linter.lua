-- For linters that a project brings itself: cmd and root_dir of a server that starts only where one of the
-- markers is found. The program in node_modules goes before the one of the system.
return function(program, arguments, markers)
  local function find(root)
    local own = vim.fs.joinpath(root, "node_modules", ".bin", program)
    if vim.fn.executable(own) == 1 then
      return own
    end
    return vim.fn.executable(program) == 1 and program or nil
  end
  return {
    cmd = function(dispatchers, config)
      local command = vim.list_extend({ find(config.root_dir) }, arguments)
      return vim.lsp.rpc.start(command, dispatchers, { cwd = config.root_dir })
    end,
    root_dir = function(buf, on_dir)
      local root = vim.fs.root(buf, markers)
      if root and find(root) then
        on_dir(root)
      end
    end,
  }
end
