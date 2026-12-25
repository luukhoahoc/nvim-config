require("mini.icons").setup()
MiniIcons.mock_nvim_web_devicons()

-- In the middle, like fff. The border is made of spaces, because the prompt is written on it.
local function in_the_middle()
  local width, height = math.floor(vim.o.columns * 0.6), math.floor(vim.o.lines * 0.6)
  return {
    anchor = "NW",
    border = "solid",
    col = math.floor((vim.o.columns - width) / 2),
    height = height,
    row = math.floor((vim.o.lines - height) / 2),
    width = width,
  }
end
require("mini.pick").setup { window = { config = in_the_middle, prompt_prefix = "❯ " } }
require("mini.extra").setup()
vim.ui.select = MiniPick.ui_select

require("mini.pairs").setup()
require("mini.bufremove").setup()

local ai = require "mini.ai"
ai.setup {
  n_lines = 500,
  custom_textobjects = {
    f = ai.gen_spec.treesitter { a = "@function.outer", i = "@function.inner" },
    c = ai.gen_spec.treesitter { a = "@class.outer", i = "@class.inner" },
    o = ai.gen_spec.treesitter {
      a = { "@block.outer", "@conditional.outer", "@loop.outer" },
      i = { "@block.inner", "@conditional.inner", "@loop.inner" },
    },
    u = ai.gen_spec.function_call(),
    e = MiniExtra.gen_ai_spec.buffer(),
  },
  -- Neovim selects the next larger and smaller piece of syntax with an and in.
  mappings = { around_next = "", inside_next = "", around_last = "", inside_last = "" },
}

require("mini.diff").setup {
  view = { style = "sign", signs = { add = "▎", change = "▎", delete = "▁" } },
  mappings = { apply = "", reset = "", textobject = "" },
}
