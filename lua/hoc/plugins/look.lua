return {
  {
    "rebelot/kanagawa.nvim",
    lazy = false,
    priority = 1000,
    opts = { transparent = true, colors = { theme = { all = { ui = { bg_gutter = "none" } } } } },
    config = function(_, opts)
      require("kanagawa").setup(opts)
      vim.cmd.colorscheme "kanagawa-wave"
    end,
  },
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      preset = "helix",
      win = { border = "none", padding = { 1, 2 } },
      icons = { mappings = false },
      spec = {
        { "<leader>a", group = "agent", mode = { "n", "x" } },
        { "<leader>b", group = "buffer" },
        { "<leader>c", group = "code", mode = { "n", "x" } },
        { "<leader>f", group = "find", mode = { "n", "x" } },
        { "<leader>g", group = "git", mode = { "n", "x" } },
        { "<leader>j", group = "abnormal" },
        { "<leader>r", group = "run", mode = { "n", "x" } },
        { "<leader>t", group = "test" },
        { "<leader>u", group = "switch" },
        { "<leader>x", group = "problems" },
      },
    },
  },
  {
    "folke/noice.nvim",
    event = "VeryLazy",
    dependencies = { "MunifTanjim/nui.nvim" },
    keys = { { "<leader>un", "<Cmd>Noice history<CR>", desc = "Earlier messages" } },
    opts = {
      views = {
        cmdline_popup = { border = { style = "none", padding = { 1, 2 } } },
        confirm = { border = { style = "none", padding = { 1, 2 } } },
      },
      routes = {
        -- Some snippets read the clipboard, and say this when it is empty.
        { filter = { event = "msg_show", kind = "echomsg", find = "^clipboard: error: Nothing is copied" }, opts = { skip = true } },
        -- Every step of every parser. lua/hoc/plugins/edit.lua says when they are ready.
        { filter = { event = "msg_show", find = "nvim%-treesitter/install/[%w_]+%]: " }, opts = { skip = true } },
      },
      -- It always opens below the cursor, and covers the line you write at the bottom of the screen.
      popupmenu = { enabled = false },
      -- blink.cmp and Neovim show these well enough.
      lsp = { signature = { enabled = false }, hover = { enabled = false } },
    },
  },
  {
    "shortcuts/no-neck-pain.nvim",
    keys = { { "<leader>uz", "<Cmd>NoNeckPain<CR>", desc = "Focus on one window" } },
    opts = { width = 120 },
  },
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = "markdown",
    keys = { { "<leader>um", "<Cmd>RenderMarkdown toggle<CR>", desc = "Rendered markdown" } },
    opts = { latex = { enabled = false } },
  },
}
