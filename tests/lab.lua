-- Runs this config in a Neovim of its own, in a small project that is made for it.
local M = {}

local root = vim.fs.dirname(vim.fs.dirname(vim.fs.abspath(debug.getinfo(1, "S").source:sub(2))))
local app = vim.fs.basename(root)
local cache = vim.fs.joinpath(vim.env.XDG_CACHE_HOME or vim.fs.joinpath(vim.env.HOME, ".cache"), "nvim-keys-test")
local data = vim.fs.joinpath(vim.env.XDG_DATA_HOME or vim.fs.joinpath(vim.env.HOME, ".local/share"), app)
M.root = root

local files = {
  [".gitignore"] = "node_modules\nignored.txt\n",
  [".oxfmtrc.json"] = "{}\n",
  ["ignored.txt"] = "nobody sees this\n",
  ["notes.md"] = "# Notes\n\nSome **words** here.\n",
  ["package.json"] = [[
{
  "name": "shop",
  "type": "module",
  "scripts": { "hello": "echo hello from a script" },
  "devDependencies": { "vitest": "*" }
}
]],
  ["tsconfig.json"] = [[
{
  "compilerOptions": { "strict": true, "noEmit": true, "module": "esnext", "moduleResolution": "bundler", "skipLibCheck": true },
  "include": ["src"]
}
]],
  ["src/cart.ts"] = [[
// TODO: take the discount into account
export interface Item {
  price: number;
  count: number;
}

export function total(items: Item[]) {
  let sum = 0;
  for (const item of items) {
    sum += item.price * item.count;
  }
  return sum;
}

console.log("total is", total([{ price: 2, count: 3 }]));
]],
  ["src/wrong.ts"] = "export const wrong: string = 1;\n",
  ["src/cart.test.ts"] = [[
import { expect, test } from "vitest";
import { total } from "./cart";

test("adds", () => {
  expect(total([{ price: 2, count: 3 }])).toBe(6);
});

test("fails", () => {
  expect(total([])).toBe(1);
});
]],
}

-- What the tests can ask inside of the Neovim they started.
local helpers = [[
T = {}
function T.name() return vim.fn.expand "%:t" end
function T.text() return table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), "\n") end
function T.disk() return table.concat(vim.fn.readfile(vim.fn.expand "%:p"), "\n") end
function T.buffers() return #vim.fn.getbufinfo { buflisted = 1 } end
function T.git(...) return vim.trim(vim.system({ "git", ... }, { text = true }):wait().stdout) end
function T.picker() return package.loaded["mini.pick"] and MiniPick.is_picker_active() or false end
function T.float() return vim.api.nvim_win_get_config(0).relative ~= "" end
function T.changes() return vim.b.minidiff_summary and vim.b.minidiff_summary.change or 0 end

-- The type hints are there, and the server has read the rest of the project.
function T.knows_types()
  local client = vim.lsp.get_clients({ bufnr = 0, method = "textDocument/inlayHint" })[1]
  return client and #vim.lsp.inlay_hint.get({ bufnr = 0 }) > 0 and vim.tbl_isempty(client.progress.pending)
end

function T.window(filetype)
  return vim.iter(vim.api.nvim_list_wins()):any(function(win)
    return vim.bo[vim.api.nvim_win_get_buf(win)].filetype == filetype
  end)
end

function T.screen()
  local lines = {}
  for row = 1, vim.o.lines do
    local cells = {}
    for column = 1, vim.o.columns do cells[column] = vim.fn.screenstring(row, column) end
    lines[row] = table.concat(cells):gsub("%s+$", "")
  end
  return table.concat(lines, "\n")
end
function T.sees(text) return T.screen():find(text, 1, true) ~= nil end

function T.messages()
  local ok, manager = pcall(require, "noice.message.manager")
  local messages = {}
  for _, message in ipairs(ok and manager.get({}, { history = true, sort = true }) or {}) do
    -- showcmd is what has been typed of a command so far. Nobody sees it.
    if message.event ~= "msg_showcmd" then
      local is_error = message.level == "error" or message.kind == "emsg" or message.kind == "lua_error"
      messages[#messages + 1] = { text = message:content(), is_error = is_error }
    end
  end
  return messages
end
function T.notified(text)
  return vim.iter(T.messages()):any(function(message) return message.text:find(text, 1, true) end)
end

-- How the tests of the project went, once none is running.
function T.results()
  local neotest = require "neotest"
  for _, adapter in ipairs(neotest.state.adapter_ids()) do
    local counts = neotest.state.status_counts(adapter)
    if counts and counts.running == 0 then
      return counts.passed .. " passed, " .. counts.failed .. " failed"
    end
  end
end
]]

local function run(command, folder)
  local result = vim.system(command, { cwd = folder, text = true }):wait()
  assert(result.code == 0, table.concat(command, " ") .. "\n" .. result.stdout .. result.stderr)
end

function M.new_project()
  if not vim.uv.fs_stat(cache .. "/node_modules/vitest") then
    vim.fn.mkdir(cache, "p")
    run({ "npm", "install", "--no-fund", "--no-audit", "vitest", "typescript", "oxfmt" }, cache)
  end
  local folder = vim.fn.tempname()
  for path, text in pairs(files) do
    local full_path = vim.fs.joinpath(folder, path)
    vim.fn.mkdir(vim.fs.dirname(full_path), "p")
    vim.fn.writefile(vim.split(text, "\n"), full_path, "b")
  end
  vim.uv.fs_symlink(cache .. "/node_modules", folder .. "/node_modules")
  run({ "git", "init", "--quiet", "--initial-branch=main" }, folder)
  run({ "git", "config", "user.name", "Test" }, folder)
  run({ "git", "config", "user.email", "test@example.com" }, folder)
  run({ "git", "add", "." }, folder)
  run({ "git", "commit", "--quiet", "-m", "first commit" }, folder)
  run({ "git", "branch", "other" }, folder)
  return folder
end

-- The plugins are the real ones. Everything that is written goes to a temporary folder.
function M.new_home()
  local home = vim.fn.tempname()
  vim.fn.mkdir(vim.fs.joinpath(home, app), "p")
  for _, name in ipairs { "lazy", "site" } do
    vim.uv.fs_symlink(vim.fs.joinpath(data, name), vim.fs.joinpath(home, app, name))
  end
  return home
end

local Child = {}
Child.__index = Child

-- The answer is for the question that Neovim asks about a .nvim-config.lua.
function M.start(folder, file, home, answer)
  home = home or M.new_home()
  -- Keeps what the tests copy out of the real clipboard.
  local clipboard = [[lua local copied = {}
    local function copy(lines) copied = lines end
    local function paste() return copied end
    vim.g.clipboard = { name = "test", copy = { ["+"] = copy, ["*"] = copy }, paste = { ["+"] = paste, ["*"] = paste } }]]
  local job = vim.fn.jobstart({ "nvim", "--embed", "--cmd", clipboard, file }, {
    cwd = folder,
    rpc = true,
    env = { NVIM_APPNAME = app, XDG_DATA_HOME = home, XDG_STATE_HOME = home .. "/state", HERDR_PANE_ID = "", TMUX = "", NVIM = "" },
  })
  local child = setmetatable({ job = job }, Child)
  vim.rpcrequest(job, "nvim_ui_attach", 170, 48, { rgb = true })
  if answer then
    vim.wait(1000)
    child:input(answer)
  end
  child:lua(helpers)
  return child
end

function Child:lua(code)
  return vim.rpcrequest(self.job, "nvim_exec_lua", code, {})
end

function Child:is_alive()
  return vim.fn.jobwait({ self.job }, 0)[1] == -1
end

function Child:input(keys)
  vim.rpcrequest(self.job, "nvim_input", keys)
end

function Child:wait_for(expression, limit)
  local code = "local ok, value = pcall(function() return " .. expression .. " end) return ok and value and true or false"
  local is_true = vim.wait(limit, function()
    local ok, value = pcall(self.lua, self, code)
    return ok and value
  end, 50)
  assert(is_true, "did not become true: " .. expression)
end

function Child:stop()
  pcall(vim.rpcnotify, self.job, "nvim_command", "qall!")
  if vim.fn.jobwait({ self.job }, 2000)[1] == -1 then
    vim.fn.jobstop(self.job)
  end
end

return M
