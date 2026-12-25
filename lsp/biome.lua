local config = require "hoc.linter"("biome", { "lsp-proxy" }, { "biome.json", "biome.jsonc" })
config.filetypes = { "css", "javascript", "javascriptreact", "json", "jsonc", "typescript", "typescriptreact" }
return config
