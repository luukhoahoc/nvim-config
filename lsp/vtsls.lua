-- For the projects whose TypeScript is older than 7. The newer ones bring a server themselves: lsp/tsgo.lua.
local typescript = require "hoc.typescript"
local hints = typescript.hints

return {
  cmd = { "vtsls", "--stdio" },
  filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
  root_dir = function(buf, on_dir)
    local root = typescript.root(buf)
    if not typescript.own_server(root) then
      on_dir(root)
    end
  end,
  settings = {
    vtsls = { autoUseWorkspaceTsdk = true, experimental = { completion = { enableServerSideFuzzyMatch = true } } },
    javascript = { inlayHints = hints, suggest = { completeFunctionCalls = true } },
    typescript = {
      inlayHints = hints,
      suggest = { completeFunctionCalls = true },
      updateImportsOnFileMove = { enabled = "always" },
    },
  },
}
