-- Keys that need no plugin. The others stand next to their plugin in lua/hoc/plugins.
-- The keys Neovim comes with keep their meaning: grn, gra, grr, gri, grt, K, ]d, ]b, ]q and so on.
local map = vim.keymap.set

local function command(text)
  return "<Cmd>" .. text .. "<CR>"
end

-- Every day
map({ "n", "i", "x", "s" }, "<C-s>", "<Cmd>write<CR><Esc>", { desc = "Save" })
map("n", "<Esc>", "<Cmd>nohlsearch<CR><Esc>", { desc = "Clear the search highlight" })
map("i", "jk", "<Esc>", { desc = "Normal mode" })
map("i", "jj", "<Esc>", { desc = "Normal mode" })
map("n", "<leader><Tab>", "<C-^>", { desc = "Last file" })
map("n", "<leader>q", command "quitall", { desc = "Quit" })

-- Lines that wrap count as several lines, except with a number in front.
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, desc = "Down" })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, desc = "Up" })

map("x", "<", "<gv", { desc = "Indent less, keep the selection" })
map("x", ">", ">gv", { desc = "Indent more, keep the selection" })
map("x", "p", "P", { desc = "Paste, keep what was copied" })

for key, side in pairs { h = "left", j = "lower", k = "upper", l = "right" } do
  local go = command("wincmd " .. key)
  map({ "n", "t" }, "<C-" .. key .. ">", go, { desc = "Go to the " .. side .. " window" })
end
map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Normal mode" })

-- Terminal
local terminal = require "hoc.terminal"
for _, key in ipairs { "<C-/>", "<C-_>" } do
  map({ "n", "t" }, key, terminal.shell, { desc = "Terminal" })
end

-- Git
local git = require "hoc.git"
map("n", "<leader>gg", terminal.lazygit, { desc = "Lazygit" })
map("n", "<leader>go", git.switch_branch, { desc = "Switch branch" })
map("n", "<leader>gc", git.changed_files, { desc = "Changed files" })
map("n", "<leader>gb", git.blame, { desc = "Who changed this line" })

-- Code and run
map("n", "<leader>ct", require("hoc.typecheck").run, { desc = "Check types" })
map({ "n", "x" }, "<leader>rr", require("hoc.run").run, { desc = "Run this file or selection" })

-- Switches
local function switch(key, text, action)
  map("n", "<leader>u" .. key, function()
    vim.notify(text .. (action() and " on" or " off"))
  end, { desc = text })
end
switch("f", "Format on save", function()
  vim.g.no_format = not vim.g.no_format
  return not vim.g.no_format
end)
switch("w", "Wrap lines", function()
  vim.wo.wrap = not vim.wo.wrap
  return vim.wo.wrap
end)
switch("s", "Spelling", function()
  vim.wo.spell = not vim.wo.spell
  return vim.wo.spell
end)
switch("h", "Type hints", function()
  vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
  return vim.lsp.inlay_hint.is_enabled()
end)
map("n", "<leader>up", command "Lazy", { desc = "Plugins" })
