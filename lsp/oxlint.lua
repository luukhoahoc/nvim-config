local config = require "hoc.linter"("oxlint", { "--lsp" }, { ".oxlintrc.json", ".oxlintrc.jsonc", "oxlint.config.ts" })
config.filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" }
return config
