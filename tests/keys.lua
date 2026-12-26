-- Presses every key of this config and looks at what happens.
--   nvim -l tests/keys.lua              all keys
--   nvim -l tests/keys.lua "Space g"    the keys that start with this
-- The first run downloads vitest, typescript and oxfmt into the cache.
local folder = vim.fs.dirname(debug.getinfo(1, "S").source:sub(2))
local lab = dofile(folder .. "/lab.lua")

-- Each test: the key, and a Lua expression that has to become true after it.
--   file, line, column   where the cursor stands, else src/cart.ts:1:1
--   before, ready        other keys to press first, and what has to be true before the key
--   settle               how many milliseconds to wait then, for a program that is not quite ready
--   select               selects this many lines first
--   shown, after         what has to be true after the key, and more keys to press then
--   wait                 how many milliseconds it may take, else 6000
local function on_total(test)
  return vim.tbl_extend("force", { line = 7, column = 18, ready = "T.knows_types()", settle = 300 }, test)
end
local function with_two_files(test)
  return vim.tbl_extend("force", { before = ":edit notes.md<CR>", ready = "T.name() == 'notes.md'" }, test)
end
local function with_change(test)
  return vim.tbl_extend("force", { line = 8, before = "ccchanged<Esc>", ready = "T.changes() == 1" }, test)
end
local function with_problem(test)
  return vim.tbl_extend("force", { file = "src/wrong.ts", ready = "#vim.diagnostic.get(0) > 0" }, test)
end
local function in_tests(test)
  return vim.tbl_extend("force", { file = "src/cart.test.ts", line = 5, wait = 20000 }, test)
end
local function after_tests(test)
  return in_tests(vim.tbl_extend("force", { before = "<Space>tf", ready = "T.results() == '1 passed, 1 failed'" }, test))
end
local function in_windows(split, back, current)
  return { before = "<C-w>" .. split .. "<C-w>" .. back, ready = "vim.fn.winnr '$' == 2 and vim.fn.winnr() == " .. current }
end

local tests = {
  -- Every day
  { "Space Space", "T.sees 'wrong.ts' and T.sees 'cart.test.ts'" },
  { "Space /", "T.sees 'count: number'", after = "count: num", shown = "T.float()" },
  { "Space /", "T.float() and T.sees '❯   price: number;'", line = 3, select = 1 },
  with_two_files { "Space ,", "T.picker() and T.sees 'cart.ts'" },
  -- The recent files come from the file that Neovim writes when it closes, so it is written and read here.
  { "Space .", "T.picker() and T.sees 'src/cart.ts'", before = ":edit notes.md<CR>:wshada!<CR>:rshada!<CR>", ready = "#vim.v.oldfiles > 0" },
  with_two_files { "Space Tab", "T.name() == 'cart.ts'" },
  { "Space '", "T.float() and T.sees 'wrong.ts'", before = "<Space><Space>wrong", ready = "T.sees 'wrong.ts'", leave = true },
  { "Space e", "vim.bo.filetype == 'oil' and T.float() and T.sees 'wrong.ts'" },
  { "-", "vim.bo.filetype == 'oil' and not T.float() and T.sees 'wrong.ts'" },
  { "Space q", "gone" },
  { "Ctrl-s", "not vim.bo.modified and T.disk():find 'changed'", before = "ochanged", ready = "vim.bo.modified" },
  { "Ctrl-/", "vim.b.hoc_name == 'shell' and vim.fn.mode() == 't'" },
  vim.tbl_extend("force", in_windows("v", "h", 1), { "Ctrl-l", "vim.fn.winnr() == 2" }),
  vim.tbl_extend("force", in_windows("v", "l", 2), { "Ctrl-h", "vim.fn.winnr() == 1" }),
  vim.tbl_extend("force", in_windows("s", "k", 1), { "Ctrl-j", "vim.fn.winnr() == 2" }),
  vim.tbl_extend("force", in_windows("s", "j", 2), { "Ctrl-k", "vim.fn.winnr() == 1" }),
  { "s", "vim.fn.line '.' == 12", after = "return<CR>" },
  { "S", "vim.fn.mode():lower() == 'v'", line = 10, column = 10, after = "a" },
  { "Ctrl-Alt-d", "require('multicursor-nvim').hasCursors()", line = 9, column = 14 },
  -- The menu of completions stays off the line that is being written, also at the bottom of the screen.
  {
    "Ctrl-x Ctrl-n",
    "vim.fn.pumvisible() == 1 and vim.split(T.screen(), '\\n')[vim.fn.screenrow()]:find '31  word0$'",
    before = ":botright 2split notes.md<CR>:call setline(1, map(range(30), '\"word\" .. v:val'))<CR>Gowo",
    ready = "T.text():find 'wo$'",
  },
  { "j k", "vim.fn.mode() == 'n' and T.text():find('^some/')", before = "isome", ready = "vim.fn.mode() == 'i'" },
  { "j j", "vim.fn.mode() == 'n' and T.text():find('^some/')", before = "isome", ready = "vim.fn.mode() == 'i'" },
  on_total { "K", "T.sees 'function total'" },
  on_total { "g d", "vim.fn.line '.' == 7", line = 15, column = 26 },
  on_total { "g r n", "T.text():find('function renamed', 1, true)", shown = "T.sees 'New Name'", after = "<C-u>renamed<CR>" },
  -- A fix for a problem: both TypeScript servers offer one. Only vtsls also offers refactors.
  {
    "g r a",
    "T.picker() and T.sees 'Add import'",
    file = "src/wrong.ts",
    before = "ototal([]);<Esc>0",
    ready = "vim.iter(vim.diagnostic.get(0)):any(function(problem) return problem.message:find 'Cannot find name' ~= nil end)",
    settle = 300,
  },
  on_total { "g r r", "vim.bo.filetype == 'qf' and T.sees 'cart.test.ts'" },
  on_total { "g r i", "vim.fn.line '.' == 7", line = 15, column = 26 },
  on_total { "g r t", "vim.fn.line '.' == 2", line = 9, column = 14 },
  with_problem { "] d", "vim.fn.line '.' == 2", before = "OlineNumber;<Esc>gg", ready = "#vim.diagnostic.get(0) >= 2", settle = 500 },
  with_two_files { "] b", "T.name() == 'cart.ts'" },
  { "] q", "T.name() == 'notes.md' and vim.fn.line '.' == 3", before = ":call setqflist([{'filename':'notes.md','lnum':1},{'filename':'notes.md','lnum':3}])<CR>", ready = "#vim.fn.getqflist() == 2" },
  { "v a n", "vim.fn.mode() == 'v' and vim.fn.line 'v' == 10 and vim.fn.col 'v' > 1", line = 10, column = 14 },

  -- Agents
  { "Space a a", "vim.w.abnormal_panel" },
  { "Space a n", "#T.messages() > 0" },
  { "Space a s", "vim.w.abnormal_panel == 'prompt' and T.text():find('cart.ts:3', 1, true)", line = 3 },
  { "Space a s", "vim.w.abnormal_panel == 'prompt' and T.text():find('cart.ts:3-4', 1, true)", line = 3, select = 2 },
  { "Space a f", "vim.w.abnormal_panel == 'prompt' and T.text():find('cart.ts', 1, true)" },
  with_problem { "Space a d", "vim.w.abnormal_panel == 'prompt' and T.text():find('error', 1, true)" },
  { "Space a p", "vim.w.abnormal_panel == 'prompt' and T.text():find 'cart.ts:3%-4.*Explain what'", line = 3, select = 2, shown = "T.picker()", after = "<CR>" },
  { "Space j j", "T.float()" },
  { "Space j n", "#T.messages() > 0" },
  { "Space j o", "vim.w.abnormal_panel" },

  -- Find
  { "Space f a", "T.picker() and T.sees 'ignored.txt'" },
  { "Space f w", "T.float() and T.sees '❯ wrong'", file = "src/wrong.ts", column = 14 },
  on_total { "Space f s", "T.picker() and T.sees 'total'" },
  on_total { "Space f S", "T.picker() and T.sees 'cart.ts'", shown = "T.picker()", after = "total" },
  with_problem { "Space f d", "T.picker() and T.sees 'src/wrong.ts'" },
  { "Space f t", "T.picker() and T.sees 'take the discount'" },
  { "Space f h", "T.picker() and T.sees 'quickfix-window'", shown = "T.picker()", after = "quickfix-w" },
  { "Space f k", "T.picker() and T.sees 'Save'", shown = "T.picker()", after = "Save" },
  { "Space f c", "T.sees 'keymaps.lua'", shown = "T.float()", after = "keymaps" },
  { "Space f r", "vim.bo.filetype == 'grug-far'" },

  -- Git
  { "Space g g", "vim.b.hoc_name == 'lazygit' and T.sees 'first commit'" },
  { "Space g o", "T.git('branch', '--show-current') == 'other'", shown = "T.picker() and T.sees 'other'", after = "other<CR>" },
  { "Space g c", "T.picker() and T.sees 'M  src/cart.ts'", before = "ccchanged<Esc>:w<CR>", ready = "T.disk():find 'changed'" },
  { "Space g l", "T.picker() and T.sees 'first commit'" },
  { "Space g b", "T.notified 'first commit'", line = 3 },
  with_change { "Space g s", "T.git('diff', '--cached'):find 'changed'" },
  with_change { "Space g r", "T.text():find 'let sum'" },
  with_change { "Space g d", "T.sees 'let sum'" },
  with_change { "] h", "vim.fn.line '.' == 8", before = "ccchanged<Esc>gg" },
  with_change { "[ h", "vim.fn.line '.' == 8", before = "ccchanged<Esc>G" },

  -- Code
  { "Space c f", "T.text() == 'export const wrong: string = 2;'", file = "src/wrong.ts", before = "ccexport  const wrong:string=2<Esc>", ready = "vim.bo.modified" },
  { "Space c t", "T.window 'trouble' and T.sees 'not assignable'", wait = 20000 },
  { "Space c d", "T.text():find('/**', 1, true)", line = 7, column = 18 },
  { "Space c r", "T.picker()", line = 8, column = 7 },
  { "Space c p", "select(2, T.text():gsub('console%.log', '')) == 2", line = 8, column = 7 },
  { "Space c c", "select(2, T.text():gsub('console%.log', '')) == 1", line = 8, column = 7, before = "<Space>cp", ready = "select(2, T.text():gsub('console%.log', '')) == 2" },

  -- Tests
  in_tests { "Space t t", "T.results() == '1 passed, 0 failed'" },
  in_tests { "Space t f", "T.results() == '1 passed, 1 failed'" },
  in_tests { "Space t a", "T.results() == '1 passed, 1 failed'" },
  after_tests { "Space t l", "T.results() ~= '1 passed, 1 failed'" },
  in_tests { "Space t s", "T.window 'neotest-summary' and T.sees 'adds'" , after = "<C-w>pE", shown = "T.window 'neotest-summary'" },
  -- The results come a moment before the output.
  after_tests { "Space t o", "T.window 'neotest-output'", line = 9, settle = 1500 },
  in_tests { "Space t w", "require('neotest').watch.is_watching(vim.fn.expand '%:p')" },
  in_tests { "Space t x", "T.notified 'No running process found'" },

  -- Run
  { "Space r r", "T.sees 'total is 6'", wait = 10000 },
  { "Space r r", "T.sees 'only this' and not T.sees 'total is 6'", line = 14, before = "ccconsole.log('only' + ' this');<Esc>", ready = "vim.bo.modified", select = 1, wait = 10000 },
  { "Space r t", "T.sees 'hello from a script'", before = "<Space>ro", ready = "T.window 'OverseerList'", shown = "T.picker()", after = "npm hello<CR>" },
  { "Space r o", "T.window 'OverseerList'" },
  { "Space r l", "T.notified 'No task has run yet'" },

  -- Problems
  with_problem { "Space x x", "T.window 'trouble' and T.sees 'wrong.ts'" },
  with_problem { "Space x b", "T.window 'trouble' and T.sees 'wrong.ts'" },
  { "Space x q", "T.window 'trouble' and T.sees 'from the list'", before = ":call setqflist([{'filename':'notes.md','lnum':1,'text':'from the '.'list'}])<CR>", ready = "#vim.fn.getqflist() == 1" },
  { "Space x t", "T.window 'trouble' and T.sees 'TODO'" },

  -- Buffers
  with_two_files { "Space b d", "T.name() == 'cart.ts' and T.buffers() == 1" },
  with_two_files { "Space b o", "T.name() == 'notes.md' and T.buffers() == 1" },

  -- Switches
  { "Space u f", "vim.g.no_format and T.notified 'Format on save off'" },
  { "Space u w", "vim.wo.wrap and T.notified 'Wrap lines on'" },
  { "Space u s", "vim.wo.spell and T.notified 'Spelling on'" },
  { "Space u z", "vim.fn.winnr '$' > 1" },
  { "Space u m", "T.sees '**words**'", file = "notes.md", ready = "not T.sees '**words**'" },
  { "Space u h", "not vim.lsp.inlay_hint.is_enabled() and T.notified 'Type hints off'" },
  { "Space u n", "T.window 'noice' and T.sees 'Wrap lines on'", before = "<Space>uw", ready = "T.notified 'Wrap lines on'" },
  { "Space u p", "vim.bo.filetype == 'lazy'" },
}

local function notation(key)
  return vim.iter(vim.split(key, " ")):fold("", function(text, part)
    local special = part == "Space" or part == "Tab"
    return text .. (special and "<" .. part .. ">" or part:gsub("^Ctrl%-Alt%-(.)$", "<C-M-%1>"):gsub("^Ctrl%-(.)$", "<C-%1>"))
  end)
end

local function press(child, test)
  child:wait_for("package.loaded['noice'] and package.loaded['mini.diff'] and vim.fn.mode() == 'n'", 8000)
  vim.rpcrequest(child.job, "nvim_win_set_cursor", 0, { test.line or 1, (test.column or 1) - 1 })
  if test.before then
    child:input(test.before)
  end
  if test.ready then
    child:wait_for(test.ready, 20000)
  end
  vim.wait(test.settle or 0)
  if test.leave then
    child:input "<Esc><Esc>"
    child:wait_for("not T.float() and vim.fn.mode() == 'n'", 3000)
  end
  if test.select then
    child:input("V" .. ("j"):rep(test.select - 1))
  end
  child:input(notation(test[1]))
  if test.shown then
    child:wait_for(test.shown, test.wait or 6000)
  end
  if test.after then
    vim.wait(400)
    child:input(test.after)
  end
  if test[2] == "gone" then
    assert(vim.wait(5000, function()
      return not child:is_alive()
    end), "is still there")
    return
  end
  child:wait_for(test[2], test.wait or 6000)
  vim.wait(200)
  for _, message in ipairs(child:lua "return T.messages()") do
    assert(not message.is_error, "error: " .. message.text)
  end
end

-- No key may be written down twice.
local function find_doubles()
  local problems, places = {}, {}
  local function add(modes, lhs, place)
    for _, mode in ipairs(type(modes) == "table" and modes or { modes or "n" }) do
      local id = mode .. " " .. vim.keycode((lhs:gsub("<leader>", "<Space>")))
      if places[id] then
        problems[#problems + 1] = ("%s in mode %s is in %s and in %s"):format(lhs, mode, places[id], place)
      end
      places[id] = place
    end
  end

  package.path = lab.root .. "/lua/?.lua;" .. package.path
  local set = vim.keymap.set
  vim.keymap.set = function(modes, lhs)
    add(modes, lhs, "keymaps.lua")
  end
  dofile(lab.root .. "/lua/hoc/keymaps.lua")
  vim.keymap.set = set
  for name in vim.fs.dir(lab.root .. "/lua/hoc/plugins") do
    for _, plugin in ipairs(dofile(lab.root .. "/lua/hoc/plugins/" .. name)) do
      for _, key in ipairs(plugin.keys or {}) do
        add(key.mode, key[1], name)
      end
    end
  end
  return problems
end

-- These mean what they mean in Vim.
local untouched = { "H", "L", "Q", "gh", "gl", "gi", "<C-e>", "<C-c>" }

-- No key may be the start of a longer one, because Neovim waits before it does the short one.
-- gc and gcc come with Neovim, and a and i always wait for the name of a text object.
local function find_wrong_maps()
  local child = lab.start(lab.new_project(), "src/cart.ts")
  child:wait_for("package.loaded['noice'] and package.loaded['mini.diff']", 8000)
  local problems = child:lua [[
    local found = {}
    for _, mode in ipairs { "n", "x", "o", "i", "t" } do
      local maps = vim.tbl_filter(function(map)
        return not vim.list_contains({ "gc", "a", "i" }, map.lhs) and map.desc ~= "which-key-trigger"
      end, vim.api.nvim_get_keymap(mode))
      for _, short in ipairs(maps) do
        for _, long in ipairs(maps) do
          if #long.lhsraw > #short.lhsraw and vim.startswith(long.lhsraw, short.lhsraw) then
            found[#found + 1] = short.lhs .. " is the start of " .. long.lhs .. " in mode " .. mode
          end
        end
      end
    end
    return found
  ]]
  for _, key in ipairs(untouched) do
    if child:lua(("return vim.fn.maparg(%q, 'n')"):format(key)) ~= "" then
      problems[#problems + 1] = key .. " does something else than in Vim"
    end
  end
  child:stop()
  return problems
end

local wanted = arg[1]
local failed, pressed = 0, 0
if not wanted then
  for _, problem in ipairs(vim.list_extend(find_doubles(), find_wrong_maps())) do
    failed = failed + 1
    print("FAIL " .. problem)
  end
end
local has_abnormal = vim.uv.fs_stat(vim.env.HOME .. "/Work/open-sources/abnormal.nvim") ~= nil
for _, test in ipairs(tests) do
  local can_press = has_abnormal or not test[1]:find "^Space [aj] "
  if can_press and (not wanted or vim.startswith(test[1], wanted)) then
    pressed = pressed + 1
    local child = lab.start(lab.new_project(), test.file or "src/cart.ts")
    local ok, failure = pcall(press, child, test)
    print((ok and "ok   " or "FAIL ") .. test[1] .. (test.select and " with a selection" or ""))
    if not ok then
      failed = failed + 1
      local _, screen = pcall(child.lua, child, "return T.screen() .. '\\n' .. vim.inspect(T.messages())")
      print(failure .. "\n" .. screen)
    end
    child:stop()
  end
end
print(("%d keys pressed, %d failed"):format(pressed, failed))
os.exit(failed == 0 and pressed > 0 and 0 or 1)
