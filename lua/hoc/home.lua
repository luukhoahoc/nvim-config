-- The first screen: files and projects you were in, one key each.
local M = {}

local logo = {
  { "▄▀▄ █▀▄ ", "█▄  █ █▀█ █▀▄ █▄ ▄█ ▄▀▄ █  " },
  { "█▀█ █▀▄ ", "█ ▀▄█ █ █ █▀▄ █ ▀ █ █▀█ █  " },
  { "▀ ▀ ▀▀  ", "▀   ▀ ▀▀▀ ▀ ▀ ▀   ▀ ▀ ▀ ▀▀▀" },
}
local width = 64
local namespace = vim.api.nvim_create_namespace "hoc-home"
local selection = vim.api.nvim_create_namespace "hoc-home-selection"

local function recent()
  local cwd = vim.fn.getcwd() .. "/"
  local here, projects, seen = {}, {}, {}
  for _, path in ipairs(vim.v.oldfiles) do
    if vim.uv.fs_stat(path) and not path:find("/.git/", 1, true) then
      if vim.startswith(path, cwd) then
        here[#here + 1] = path:sub(#cwd + 1)
      end
      local root = vim.fs.root(path, ".git")
      if root and not seen[root] and root .. "/" ~= cwd then
        seen[root] = true
        projects[#projects + 1] = root
      end
    end
  end
  return vim.list_slice(here, 1, 5), vim.list_slice(projects, 1, 4)
end

function M.open()
  local buf = vim.api.nvim_get_current_buf()
  local lines, marks, targets = {}, {}, {}
  local left = math.max(0, math.floor((vim.o.columns - width) / 2))

  -- parts are { text, highlight }.
  local function add(parts, run)
    local text = (" "):rep(left)
    for _, item in ipairs(parts) do
      marks[#marks + 1] = { #lines, #text, #text + #item[1], item[2] }
      text = text .. item[1]
    end
    lines[#lines + 1] = text
    targets[#lines] = run
  end
  local function row(key, text, detail, run)
    local gap = math.max(1, width - 3 - vim.fn.strdisplaywidth(text .. detail))
    add({ { key .. "  ", "HocKey" }, { text, "HocText" }, { (" "):rep(gap) .. detail, "HocQuiet" } }, run)
    vim.keymap.set("n", key, run, { buffer = buf, nowait = true, desc = text })
  end

  local here, projects = recent()
  local height = 19 + #here + #projects
  for _ = 1, math.max(1, math.floor((vim.o.lines - height) / 2)) do
    add {}
  end
  for _, text in ipairs(logo) do
    add { { text[1], "HocLogoAb" }, { text[2], "HocLogo" } }
  end
  add {}
  add {}
  if #here > 0 then
    add { { "Files here", "HocTitle" } }
    for index, path in ipairs(here) do
      local folder = vim.fs.dirname(path)
      row(tostring(index), vim.fs.basename(path), folder == "." and "" or folder, function()
        vim.cmd.edit(vim.fn.fnameescape(path))
      end)
    end
    add {}
  end
  if #projects > 0 then
    add { { "Projects", "HocTitle" } }
    for index, root in ipairs(projects) do
      row(tostring(#here + index), vim.fs.basename(root), vim.fn.fnamemodify(vim.fs.dirname(root), ":~"), function()
        vim.cmd.cd(vim.fn.fnameescape(root))
        M.open()
      end)
    end
    add {}
  end
  add { { "Start", "HocTitle" } }
  if require("lazy.core.config").plugins["abnormal.nvim"] then
    row("a", "Agents", "Space aa", function() vim.cmd "Abnormal" end)
  end
  row("f", "Find files", "Space Space", function() require("fff").find_files() end)
  row("g", "Search in files", "Space /", function() require("fff").live_grep() end)
  row("s", "Files open last time here", "", function() require("persistence").load() end)
  row("c", "Config", "Space fc", function() require("fff").find_files_in_dir(vim.fn.stdpath "config") end)
  row("l", "Plugins", "Space up", function() vim.cmd "Lazy" end)
  row("q", "Quit", "Space q", function() vim.cmd "qa" end)

  vim.bo[buf].modifiable = true
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.api.nvim_buf_clear_namespace(buf, namespace, 0, -1)
  for _, mark in ipairs(marks) do
    vim.api.nvim_buf_set_extmark(buf, namespace, mark[1], mark[2], { end_col = mark[3], hl_group = mark[4] })
  end
  vim.bo[buf].modifiable = false
  vim.bo[buf].modified = false
  vim.bo[buf].buftype = "nofile"
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].filetype = "hoc-home"
  for option, value in pairs { number = false, relativenumber = false, signcolumn = "no", cursorline = false } do
    vim.api.nvim_set_option_value(option, value, { scope = "local", win = 0 })
  end

  local function select(line)
    vim.api.nvim_win_set_cursor(0, { line, left })
    vim.api.nvim_buf_clear_namespace(buf, selection, 0, -1)
    vim.api.nvim_buf_set_extmark(buf, selection, line - 1, left, { end_col = #lines[line], hl_group = "HocSelected", priority = 50 })
  end
  local function move(step)
    return function()
      local line = vim.api.nvim_win_get_cursor(0)[1]
      repeat
        line = line + step
      until targets[line] or line < 1 or line > #lines
      if targets[line] then
        select(line)
      end
    end
  end
  for key, step in pairs { j = 1, ["<Down>"] = 1, k = -1, ["<Up>"] = -1 } do
    vim.keymap.set("n", key, move(step), { buffer = buf })
  end
  vim.keymap.set("n", "<CR>", function()
    targets[vim.api.nvim_win_get_cursor(0)[1]]()
  end, { buffer = buf })
  vim.api.nvim_win_set_cursor(0, { 1, 0 })
  move(1)()
end

vim.api.nvim_create_autocmd("VimEnter", {
  callback = function()
    if vim.fn.argc() == 0 and vim.api.nvim_buf_get_name(0) == "" and vim.api.nvim_buf_line_count(0) == 1 and vim.api.nvim_get_current_line() == "" then
      M.open()
    end
  end,
})

return M
