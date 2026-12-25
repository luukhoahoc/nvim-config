-- fff finds files and text. mini.pick shows every other list.
local function fff(name, ...)
  local arguments = { ... }
  return function()
    require("fff")[name](unpack(arguments))
  end
end

local function pick(name, options)
  return function()
    require("mini.extra").pickers[name](options)
  end
end

local function all_files()
  local command = { "fd", "--hidden", "--no-ignore", "--type", "file", "--exclude", ".git" }
  require("mini.pick").builtin.cli({ command = command }, { source = { name = "All files" } })
end

local function todos()
  require("mini.pick").builtin.grep { pattern = [[\b(TODO|FIXME|FIX|HACK|BUG|NOTE)\b:]] }
end

local function resume()
  if not require("fff").resume() then
    require("mini.pick").builtin.resume()
  end
end

return {
  {
    "dmtrKovalenko/fff.nvim",
    build = function()
      require("fff.download").download_or_build_binary()
    end,
    keys = {
      { "<leader><Space>", fff "find_files", desc = "Find files" },
      { "<leader>/", fff "live_grep", desc = "Search in files" },
      { "<leader>/", fff "live_grep_under_cursor", mode = "x", desc = "Search the selection in files" },
      { "<leader>fw", fff "live_grep_under_cursor", desc = "Word under the cursor" },
      { "<leader>'", resume, desc = "Last search again" },
      { "<leader>fc", fff("find_files_in_dir", vim.fn.stdpath "config"), desc = "Config of Neovim" },
    },
    opts = {
      prompt = "❯ ",
      title = "Files",
      layout = { height = 0.8, width = 0.8, prompt_position = "top" },
    },
  },
  {
    "nvim-mini/mini.nvim",
    event = "VeryLazy",
    keys = {
      { "<leader>,", "<Cmd>Pick buffers<CR>", desc = "Open files" },
      { "<leader>.", pick "oldfiles", desc = "Recent files" },
      { "<leader>fa", all_files, desc = "All files, ignored ones too" },
      { "<leader>fs", pick("lsp", { scope = "document_symbol" }), desc = "Symbols of this file" },
      { "<leader>fS", pick("lsp", { scope = "workspace_symbol_live" }), desc = "Symbols of the project" },
      { "<leader>fd", pick "diagnostic", desc = "Problems" },
      { "<leader>ft", todos, desc = "Todo comments" },
      { "<leader>fh", "<Cmd>Pick help<CR>", desc = "Help" },
      { "<leader>fk", pick "keymaps", desc = "Keys" },
    },
    config = function()
      require "hoc.mini"
    end,
  },
  -- abnormal.nvim asks for this one, and mini.nvim has it already.
  { "nvim-mini/mini.pick", enabled = false },
  {
    "stevearc/oil.nvim",
    lazy = false,
    keys = {
      { "-", "<Cmd>Oil<CR>", desc = "Folder of this file" },
      {
        "<leader>e",
        function()
          require("oil").toggle_float()
        end,
        desc = "Folder of this file, on top",
      },
    },
    opts = {
      skip_confirm_for_simple_edits = true,
      float = { max_width = 100, max_height = 30 },
      keymaps = {
        q = { "actions.close", mode = "n" },
        -- These stay what they are everywhere else.
        ["<C-h>"] = false,
        ["<C-l>"] = false,
        ["<C-s>"] = "<Cmd>write<CR>",
      },
    },
  },
  {
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = {},
    keys = {
      {
        "s",
        function()
          require("flash").jump()
        end,
        mode = { "n", "x", "o" },
        desc = "Jump to text",
      },
      {
        "S",
        function()
          require("flash").treesitter()
        end,
        mode = { "n", "x", "o" },
        desc = "Select by syntax",
      },
    },
  },
  {
    "MagicDuck/grug-far.nvim",
    keys = {
      {
        "<leader>fr",
        function()
          require("grug-far").open { transient = true }
        end,
        mode = { "n", "x" },
        desc = "Find and replace",
      },
    },
    opts = { headerMaxWidth = 80 },
  },
}
