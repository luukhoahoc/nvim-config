-- The server that TypeScript 7 brings itself. It takes the place of vtsls in the projects that have it.
local typescript = require "hoc.typescript"

return {
  cmd = function(dispatchers, config)
    local command = { typescript.own_server(config.root_dir), "--lsp", "--stdio" }
    return vim.lsp.rpc.start(command, dispatchers, { cwd = config.root_dir })
  end,
  filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
  root_dir = function(buf, on_dir)
    local root = typescript.root(buf)
    if typescript.own_server(root) then
      on_dir(root)
    end
  end,
  settings = {
    javascript = { inlayHints = typescript.hints },
    typescript = { inlayHints = typescript.hints },
  },
}
