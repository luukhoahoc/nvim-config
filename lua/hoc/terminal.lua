-- A shell below the code, lazygit on top of it, and the output of programs. The first two stay alive while hidden.
local M = {}

local buffers = {}

local function open_below(buf)
  vim.api.nvim_open_win(buf, true, { split = "below", win = -1, height = 15, style = "minimal" })
end

local function open_on_top(buf)
  local width, height = math.floor(vim.o.columns * 0.95), math.floor(vim.o.lines * 0.92)
  vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    col = math.floor((vim.o.columns - width) / 2),
    row = math.floor((vim.o.lines - height) / 2),
    style = "minimal",
  })
end

local function new_buffer(name)
  local buf = vim.api.nvim_create_buf(false, true)
  buffers[name] = buf
  vim.b[buf].hoc_name = name
  return buf
end

local function delete(buf)
  if buf and vim.api.nvim_buf_is_valid(buf) then
    vim.api.nvim_buf_delete(buf, { force = true })
  end
end

local function start(command, on_exit)
  vim.wo[0][0].winhighlight = "Normal:HocSide,EndOfBuffer:HocSide,NormalFloat:HocSide"
  vim.fn.jobstart(command, { term = true, on_exit = on_exit })
  vim.cmd.startinsert()
end

local function toggle(name, command, open_window)
  local buf = buffers[name]
  local is_running = buf and vim.api.nvim_buf_is_valid(buf)
  local win = is_running and vim.fn.bufwinid(buf) or -1
  if win ~= -1 then
    vim.api.nvim_win_close(win, true)
  elseif is_running then
    open_window(buf)
    vim.cmd.startinsert()
  else
    buf = new_buffer(name)
    open_window(buf)
    start(command, function()
      delete(buf)
      vim.cmd.checktime()
      vim.api.nvim_exec_autocmds("User", { pattern = "HocBranch" })
    end)
  end
  return buf
end

function M.shell()
  toggle("shell", vim.o.shell, open_below)
end

function M.lazygit()
  if vim.fn.executable "lazygit" == 0 then
    vim.notify "lazygit is not installed"
    return
  end
  local buf = toggle("lazygit", "lazygit", open_on_top)
  -- lazygit uses these keys itself.
  for _, key in ipairs { "<Esc>", "<C-h>", "<C-j>", "<C-k>", "<C-l>" } do
    vim.keymap.set("t", key, key, { buffer = buf, nowait = true })
  end
end

-- The output stays until q, or until something else runs.
function M.run(command)
  delete(buffers.output)
  local buf = new_buffer "output"
  open_below(buf)
  vim.keymap.set("n", "q", "<Cmd>close<CR>", { buffer = buf, nowait = true, desc = "Close" })
  start(command, function()
    if vim.api.nvim_get_current_buf() == buf then
      vim.cmd.stopinsert()
    end
  end)
end

return M
