local languages = {
  "bash", "c", "cpp", "css", "diff", "gitcommit", "go", "gomod", "html", "javascript", "jsdoc", "json", "lua",
  "markdown", "markdown_inline", "python", "query", "regex", "rust", "scss", "toml", "tsx", "typescript", "vim",
  "vimdoc", "yaml",
}

-- Only on the first start, and when the list above has grown.
local function install_parsers()
  local installed = require("nvim-treesitter").get_installed "parsers"
  local missing = vim.tbl_filter(function(language)
    return not vim.list_contains(installed, language)
  end, languages)
  if #missing == 0 then
    return
  end
  vim.notify(("Downloading the parsers of %d languages"):format(#missing))
  require("nvim-treesitter").install(missing):await(vim.schedule_wrap(function(failure, is_complete)
    if failure or not is_complete then
      vim.notify("Some parsers are missing. :checkhealth nvim-treesitter says more", vim.log.levels.WARN)
    else
      vim.notify "The parsers are ready"
    end
  end))
end

return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    build = ":TSUpdate",
    lazy = false,
    config = function()
      -- After noice.nvim has started. Before that, Neovim stops at the many messages and waits for a key.
      vim.api.nvim_create_autocmd("User", {
        pattern = "VeryLazy",
        once = true,
        callback = function()
          vim.defer_fn(install_parsers, 500)
        end,
      })
      vim.treesitter.language.register("bash", "env")
      vim.api.nvim_create_autocmd("FileType", {
        callback = function(event)
          if pcall(vim.treesitter.start, event.buf) then
            vim.bo[event.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })
    end,
  },
  -- The functions and classes that mini.ai selects.
  { "nvim-treesitter/nvim-treesitter-textobjects", branch = "main", event = "VeryLazy" },
  {
    "saghen/blink.cmp",
    version = "1.*",
    event = "InsertEnter",
    dependencies = { "rafamadriz/friendly-snippets" },
    opts = {
      keymap = { preset = "enter" },
      cmdline = { enabled = false },
      completion = { documentation = { auto_show = true }, menu = { border = "none" } },
      sources = { default = { "lsp", "path", "snippets", "buffer" } },
    },
  },
  { "folke/ts-comments.nvim", event = "VeryLazy", opts = {} },
  {
    "jake-stewart/multicursor.nvim",
    branch = "1.0",
    keys = {
      {
        "<C-M-d>",
        function()
          require("multicursor-nvim").matchAddCursor(1)
        end,
        mode = { "n", "x" },
        desc = "One more cursor at the next match",
      },
    },
    config = function()
      local cursors = require "multicursor-nvim"
      cursors.setup()
      -- Only while there is more than one cursor.
      cursors.addKeymapLayer(function(map)
        map("n", "<Esc>", cursors.clearCursors)
      end)
    end,
  },
  {
    "danymat/neogen",
    keys = { { "<leader>cd", "<Cmd>Neogen<CR>", desc = "Write a doc comment" } },
    opts = {},
  },
  {
    "ThePrimeagen/refactoring.nvim",
    dependencies = { "lewis6991/async.nvim", "nvim-lua/plenary.nvim" },
    keys = {
      {
        "<leader>cr",
        function()
          require("refactoring").select_refactor()
        end,
        mode = { "n", "x" },
        desc = "Refactor",
      },
      {
        "<leader>cp",
        function()
          local print_variable = require("refactoring.debug").print_var { output_location = "below" }
          return vim.fn.mode() == "n" and print_variable .. "iw" or print_variable
        end,
        mode = { "n", "x" },
        expr = true,
        desc = "Print this variable",
      },
      {
        "<leader>cc",
        function()
          -- "ie" is the whole file, from lua/hoc/mini.lua.
          return require("refactoring.debug").cleanup { restore_view = true } .. "ie"
        end,
        expr = true,
        remap = true,
        desc = "Remove the prints",
      },
    },
    opts = {},
  },
}
