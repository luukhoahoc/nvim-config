-- Starts the language servers that are installed. Their settings are in the folder lsp.

-- The name of the settings and the program they need.
local servers = {
  clangd = "clangd",
  eslint = "vscode-eslint-language-server",
  gopls = "gopls",
  jsonls = "vscode-json-language-server",
  lua_ls = "lua-language-server",
  ruff = "ruff",
  rust_analyzer = "rust-analyzer",
  tailwindcss = "tailwindcss-language-server",
  ty = "ty",
  vtsls = "vtsls",
}
for name, program in pairs(servers) do
  if vim.fn.executable(program) == 1 then
    vim.lsp.enable(name)
  end
end
vim.lsp.enable { "biome", "oxlint", "tsgo" }
vim.lsp.inlay_hint.enable()

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(event)
    vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = event.buf, desc = "Go to the definition" })
  end,
})
