local group = vim.api.nvim_create_augroup("hoc", { clear = true })

local function on(events, callback, pattern)
  vim.api.nvim_create_autocmd(events, { group = group, pattern = pattern, callback = callback })
end

-- Agents and lazygit change files while Neovim is open.
on({ "FocusGained", "TermLeave", "TermClose" }, function()
  if vim.fn.getcmdwintype() == "" then
    vim.cmd.checktime()
  end
end)

on("TextYankPost", function()
  vim.hl.on_yank()
end)

on("VimResized", function()
  vim.cmd "wincmd ="
end)

on("BufReadPost", function(event)
  local line = vim.api.nvim_buf_get_mark(event.buf, '"')[1]
  if vim.bo[event.buf].filetype ~= "gitcommit" and line > 1 and line <= vim.api.nvim_buf_line_count(event.buf) then
    vim.cmd 'normal! g`"'
  end
end)

on("BufWritePre", function(event)
  if not event.match:find "^%w+://" then
    vim.fn.mkdir(vim.fs.dirname(event.match), "p")
  end
end)

on("FileType", function()
  vim.opt_local.wrap = true
end, { "markdown", "gitcommit", "text" })

on("FileType", function(event)
  vim.keymap.set("n", "q", "<Cmd>close<CR>", { buffer = event.buf, nowait = true, desc = "Close" })
end, { "checkhealth", "help", "man", "qf", "neotest-output", "neotest-output-panel", "neotest-summary" })
