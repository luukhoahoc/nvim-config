local web = { "oxfmt", "biome", "prettier", stop_after_first = true }
local scripts = { javascript = true, javascriptreact = true, typescript = true, typescriptreact = true }

local function test(name, method, get_argument)
  return function()
    require("neotest")[name][method](get_argument and get_argument())
  end
end

local function this_file()
  return vim.fn.expand "%:p"
end

local function this_package()
  return vim.fs.root(0, "package.json") or vim.fn.getcwd()
end

local function format()
  local conform = require "conform"
  local options = { lsp_format = "fallback", timeout_ms = 3000 }
  local formatters, uses_server = conform.list_formatters_to_run(0, options)
  if #formatters == 0 and not uses_server then
    vim.notify "Nothing here can format this file"
    return
  end
  conform.format(options)
end

return {
  {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    cmd = "ConformInfo",
    keys = {
      { "<leader>cf", format, mode = { "n", "x" }, desc = "Format" },
    },
    opts = {
      -- Not on every save. The key says it.
      notify_no_formatters = false,
      formatters_by_ft = {
        c = { "clang-format" },
        cpp = { "clang-format" },
        css = web,
        go = { "goimports", "gofmt", stop_after_first = true },
        html = web,
        javascript = web,
        javascriptreact = web,
        json = web,
        jsonc = web,
        lua = { "stylua" },
        markdown = web,
        python = { "ruff_format" },
        rust = { "rustfmt" },
        scss = web,
        typescript = web,
        typescriptreact = web,
        yaml = web,
      },
      formatters = {
        -- Only in projects that ask for them. conform also takes any vite.config.ts for oxfmt.
        oxfmt = {
          require_cwd = true,
          cwd = function(_, context)
            return vim.fs.root(context.filename, { ".oxfmtrc.json", ".oxfmtrc.jsonc", "oxfmt.config.ts" })
          end,
        },
        biome = { require_cwd = true },
      },
      format_on_save = function(buf)
        if vim.g.no_format then
          return
        end
        -- The style of the language server is not the style of the project.
        local is_script = scripts[vim.bo[buf].filetype]
        return { lsp_format = is_script and "never" or "fallback", timeout_ms = 3000 }
      end,
    },
  },
  {
    "mfussenegger/nvim-lint",
    event = "VeryLazy",
    config = function()
      -- Spelling, in projects with a word list. The other linters are language servers.
      local configs = { "cspell.json", ".cspell.json", "cspell.config.yaml", "cspell.config.js", "cspell.yaml" }
      vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost", "InsertLeave" }, {
        callback = function(event)
          if vim.bo[event.buf].buftype == "" and vim.fs.root(event.buf, configs) and vim.fn.executable "cspell" == 1 then
            require("lint").try_lint "cspell"
          end
        end,
      })
    end,
  },
  {
    "folke/trouble.nvim",
    cmd = "Trouble",
    keys = {
      { "<leader>xx", "<Cmd>Trouble diagnostics toggle focus=true<CR>", desc = "Problems of the project" },
      { "<leader>xb", "<Cmd>Trouble diagnostics toggle focus=true filter.buf=0<CR>", desc = "Problems of this file" },
      { "<leader>xq", "<Cmd>Trouble qflist toggle focus=true<CR>", desc = "Quickfix list" },
      { "<leader>xt", "<Cmd>Trouble todo toggle focus=true<CR>", desc = "Todo comments" },
    },
    opts = {},
  },
  {
    "folke/todo-comments.nvim",
    event = "VeryLazy",
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = { signs = false },
  },
  { "dmmulroy/ts-error-translator.nvim", ft = { "typescript", "typescriptreact" }, opts = {} },
  {
    "nvim-neotest/neotest",
    dependencies = { "nvim-neotest/nvim-nio", "nvim-lua/plenary.nvim", "marilari88/neotest-vitest" },
    keys = {
      { "<leader>tt", test("run", "run"), desc = "Nearest test" },
      { "<leader>tf", test("run", "run", this_file), desc = "Tests of this file" },
      { "<leader>ta", test("run", "run", this_package), desc = "All tests of this package" },
      { "<leader>tl", test("run", "run_last"), desc = "Last test again" },
      { "<leader>ts", test("summary", "toggle"), desc = "List of tests" },
      {
        "<leader>to",
        function()
          require("neotest").output.open { enter = true, auto_close = true }
        end,
        desc = "Output of this test",
      },
      { "<leader>tw", test("watch", "toggle", this_file), desc = "Watch this file" },
      { "<leader>tx", test("run", "stop"), desc = "Stop" },
    },
    config = function()
      local vitest = require "neotest-vitest" {
        -- In a monorepo, each package has its own config.
        cwd = function(path)
          return vim.fs.root(path, { "vitest.config.ts", "vitest.config.js", "vite.config.ts", "vite.config.js", "package.json" })
        end,
      }
      require("neotest").setup {
        adapters = { vitest },
        output = { open_on_run = false },
        status = { virtual_text = true },
        floating = { border = "solid" },
      }
    end,
  },
  {
    "stevearc/overseer.nvim",
    version = "v1.6.0",
    keys = {
      { "<leader>rt", "<Cmd>OverseerRun<CR>", desc = "Pick a task" },
      { "<leader>ro", "<Cmd>OverseerToggle bottom<CR>", desc = "List of tasks" },
      {
        "<leader>rl",
        function()
          local overseer = require "overseer"
          local last = overseer.list_tasks({ recent_first = true })[1]
          if last then
            overseer.run_action(last, "restart")
          else
            vim.notify "No task has run yet"
          end
        end,
        desc = "Last task again",
      },
    },
    opts = {
      dap = false,
      form = { border = "solid" },
      confirm = { border = "solid" },
      task_win = { border = "solid" },
      help_win = { border = "solid" },
    },
  },
}
