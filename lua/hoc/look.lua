-- Colours and the statusline. Both use the same tones as abnormal.nvim, mixed from the colorscheme.
local M = {}

local modes = {
  n = { "ABNORMAL", "HocNormal" },
  i = { "INSERT", "HocInsert" },
  v = { "VISUAL", "HocVisual" },
  V = { "VISUAL LINE", "HocVisual" },
  ["\22"] = { "VISUAL BLOCK", "HocVisual" },
  R = { "REPLACE", "HocReplace" },
  c = { "COMMAND", "HocCommand" },
  t = { "TERMINAL", "HocInsert" },
}

-- What the statusline calls the windows that are not files.
local names = {
  fff_input = "Search",
  minipick = "Pick",
  noice = "Messages",
  trouble = "Problems",
  ["grug-far"] = "Find and replace",
  ["neotest-summary"] = "Tests",
  ["neotest-output"] = "Test output",
  OverseerList = "Tasks",
}

local function paint()
  local palette = require("kanagawa.colors").setup({ theme = "wave" }).palette
  local groups = {
    HocBar = { bg = palette.sumiInk0, fg = palette.oldWhite },
    HocStrong = { bg = palette.sumiInk0, fg = palette.fujiWhite, bold = true },
    HocDim = { bg = palette.sumiInk0, fg = palette.springViolet1 },
    HocError = { bg = palette.sumiInk0, fg = palette.waveRed },
    HocWarn = { bg = palette.sumiInk0, fg = palette.roninYellow, bold = true },
    HocWork = { bg = palette.sumiInk0, fg = palette.crystalBlue },
    HocNormal = { bg = palette.oniViolet, fg = palette.sumiInk0, bold = true },
    HocInsert = { bg = palette.springGreen, fg = palette.sumiInk0, bold = true },
    HocVisual = { bg = palette.surimiOrange, fg = palette.sumiInk0, bold = true },
    HocReplace = { bg = palette.waveRed, fg = palette.sumiInk0, bold = true },
    HocCommand = { bg = palette.crystalBlue, fg = palette.sumiInk0, bold = true },
    HocLogoAb = { fg = palette.surimiOrange, bold = true },
    HocLogo = { fg = palette.sumiInk6, bold = true },
    HocTitle = { fg = palette.oniViolet, bold = true },
    HocKey = { fg = palette.surimiOrange, bold = true },
    HocText = { fg = palette.fujiWhite },
    HocQuiet = { fg = palette.springViolet1 },
    HocSide = { bg = palette.sumiInk0, fg = palette.fujiWhite },
    HocSelected = { bg = palette.waveBlue1 },
    -- Floating windows are flat and raised, without a line around them.
    NormalFloat = { bg = palette.sumiInk4, fg = palette.fujiWhite },
    FloatBorder = { bg = palette.sumiInk4, fg = palette.sumiInk4 },
    FloatTitle = { bg = palette.crystalBlue, fg = palette.sumiInk0, bold = true },
    MiniPickNormal = { link = "NormalFloat" },
    MiniPickBorder = { link = "FloatBorder" },
    MiniPickBorderBusy = { link = "FloatBorder" },
    MiniPickBorderText = { bg = palette.sumiInk4, fg = palette.springViolet1 },
    MiniPickPrompt = { bg = palette.sumiInk4, fg = palette.fujiWhite },
    MiniPickPromptPrefix = { bg = palette.sumiInk4, fg = palette.surimiOrange },
    MiniPickMatchCurrent = { bg = palette.waveBlue1 },
    MiniPickMatchRanges = { fg = palette.surimiOrange, bold = true },
    NoiceCmdlinePopup = { link = "NormalFloat" },
    BlinkCmpMenu = { link = "NormalFloat" },
    BlinkCmpDoc = { bg = palette.sumiInk5, fg = palette.fujiWhite },
    WhichKeyNormal = { bg = palette.sumiInk4 },
    WhichKeyTitle = { bg = palette.crystalBlue, fg = palette.sumiInk0, bold = true },
    CursorLineNr = { fg = palette.surimiOrange, bold = true },
  }
  for name, value in pairs(groups) do
    vim.api.nvim_set_hl(0, name, value)
  end
end

local function part(group, text)
  return "%#" .. group .. "#" .. text:gsub("%%", "%%%%")
end

-- Only looks at abnormal when it is loaded already.
local function agents()
  local store = package.loaded["abnormal.store"]
  local waiting, working = 0, 0
  for _, session in ipairs(store and store.sessions or {}) do
    waiting = waiting + (session.state == "waiting" and 1 or 0)
    working = working + (session.state == "working" and 1 or 0)
  end
  return (waiting > 0 and part("HocWarn", "● " .. waiting .. " needs you  ") or "")
    .. (working > 0 and part("HocWork", "◆ " .. working .. " working  ") or "")
end

local function problems()
  local counts = vim.diagnostic.count(0)
  local errors, warnings = counts[vim.diagnostic.severity.ERROR], counts[vim.diagnostic.severity.WARN]
  return (errors and part("HocError", "✗ " .. errors .. "  ") or "") .. (warnings and part("HocWarn", "! " .. warnings .. "  ") or "")
end

local function branch()
  local summary = vim.b.minidiff_summary
  local head = vim.b.hoc_branch or ""
  local lines = summary and (summary.add or 0) + (summary.change or 0) + (summary.delete or 0) or 0
  return head == "" and "" or part("HocBar", " " .. head .. (lines > 0 and " ±" .. lines or "") .. "  ")
end

local function file_name()
  local filetype = vim.bo.filetype
  if filetype == "hoc-home" then
    return vim.fn.fnamemodify(vim.fn.getcwd(), ":~")
  elseif filetype == "oil" then
    return vim.fn.fnamemodify(require("oil").get_current_dir() or "", ":~:.")
  elseif vim.bo.buftype ~= "" then
    return vim.b.hoc_name or names[filetype] or filetype
  end
  return vim.fn.expand "%:~:."
end

function M.statusline()
  local mode = modes[vim.fn.mode()] or modes.n
  local name = file_name()
  return part(mode[2], " " .. mode[1] .. " ")
    .. branch()
    .. part("HocStrong", (vim.b.hoc_branch and "" or " ") .. name .. (vim.bo.modified and " ●" or ""))
    .. part("HocBar", "  ")
    .. problems()
    .. "%="
    .. agents()
    .. (vim.bo.buftype ~= "" and "" or part("HocDim", vim.bo.filetype .. (vim.bo.filetype ~= "" and "  " or "")) .. "%#HocBar#%l:%c ")
end

local function read_branch(event)
  if vim.bo[event.buf].buftype ~= "" and vim.bo[event.buf].filetype ~= "hoc-home" then
    return
  end
  local name = vim.api.nvim_buf_get_name(event.buf)
  local folder = name ~= "" and vim.fs.dirname(name) or vim.fn.getcwd()
  if vim.fn.isdirectory(folder) == 0 then
    return
  end
  vim.system({ "git", "-C", folder, "branch", "--show-current" }, { text = true }, vim.schedule_wrap(function(result)
    if result.code == 0 and vim.api.nvim_buf_is_valid(event.buf) then
      vim.b[event.buf].hoc_branch = vim.trim(result.stdout)
      vim.cmd.redrawstatus()
    end
  end))
end
vim.api.nvim_create_autocmd({ "BufEnter", "FocusGained" }, { callback = read_branch })
-- lua/hoc/git.lua and lua/hoc/terminal.lua tell when the branch may have changed.
vim.api.nvim_create_autocmd("User", { pattern = "HocBranch", callback = read_branch })
vim.api.nvim_create_autocmd("ColorScheme", { callback = paint })
paint()
vim.o.statusline = "%!v:lua.require'hoc.look'.statusline()"

return M
