local markers = {
  "eslint.config.js", "eslint.config.mjs", "eslint.config.cjs", "eslint.config.ts",
  ".eslintrc", ".eslintrc.js", ".eslintrc.cjs", ".eslintrc.json", ".eslintrc.yaml", ".eslintrc.yml",
}

return {
  cmd = { "vscode-eslint-language-server", "--stdio" },
  filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
  root_markers = markers,
  workspace_required = true,
  settings = {
    validate = "on",
    run = "onType",
    problems = {},
    rulesCustomizations = {},
    nodePath = "",
    experimental = {},
    workingDirectory = { mode = "location" },
  },
  -- The server does nothing without the folder in its settings.
  before_init = function(_, config)
    config.settings.workspaceFolder = { uri = vim.uri_from_fname(config.root_dir), name = vim.fs.basename(config.root_dir) }
  end,
}
