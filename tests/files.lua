-- Opens, changes and saves files, and looks for wrong text and for messages nobody asked for.
--   nvim -l tests/files.lua
local folder = vim.fs.dirname(debug.getinfo(1, "S").source:sub(2))
local lab = dofile(folder .. "/lab.lua")
local started = "package.loaded['noice'] and package.loaded['mini.diff'] and vim.fn.mode() == 'n'"

local function write(path, text)
  vim.fn.writefile(vim.split(text, "\n"), path, "b")
end
local function read(path)
  return table.concat(vim.fn.readfile(path, "b"), "\n")
end

-- What each file looks like before and after it is saved. Without the program that formats it, it stays as it is.
local ugly = "export  function Total( ){return <b className='x'>hi</b>}\n"
local samples = {
  { "src/total.tsx", ugly, 'export function Total() {\n  return <b className="x">hi</b>;\n}\n' },
  { "src/shop.lua", "local   x = 1\nprint(x)\n", nil, "stylua" },
  { "src/main.cpp", "int main( ){return 0;}\n", "int main() { return 0; }\n", "clang-format" },
  { "list.md", "# List\n\n* one\n* two\n", "# List\n\n- one\n- two\n" },
  { "plain.txt", "nothing   to do\n", "nothing   to do\n" },
}
for _, sample in ipairs(samples) do
  local path, before, after, program = unpack(sample)
  local project = lab.new_project()
  local full_path = vim.fs.joinpath(project, path)
  write(full_path, before)
  local child = lab.start(project, path)
  child:wait_for(started, 8000)
  vim.wait(1500)
  -- A change and its opposite, so that there is something to save.
  child:input "ox<BS><Esc>dd<C-s>"
  child:wait_for("not vim.bo.modified", 5000)
  vim.wait(1500)
  if not program or vim.fn.executable(program) == 1 then
    assert(not after or read(full_path) == after, path .. " became\n" .. read(full_path))
  end
  for _, message in ipairs(child:lua "return T.messages()") do
    -- Neovim says which file it opened and saved, and the language servers say how far they are.
    local is_expected = message.text:find(path, 1, true) or message.text:find "vtsls" or message.text:find "tsgo" or message.text:find "clangd"
    assert(is_expected and not message.is_error, path .. " says: " .. message.text)
  end
  child:stop()
  print("ok   " .. path)
end

-- The settings of a project run only after the file has been read and trusted.
local project, home = lab.new_project(), lab.new_home()
write(project .. "/.nvim-config.lua", "vim.fn.writefile({ 'I ran' }, 'trace')\n")
local function has_run(answer, keys, file)
  local child = lab.start(project, file, home, answer)
  child:wait_for(file and started or "package.loaded['noice'] and vim.fn.mode() == 'n'", 8000)
  if keys then
    child:input(keys)
    vim.wait(500)
  end
  child:stop()
  return vim.uv.fs_stat(project .. "/trace") ~= nil
end
-- The cursor is in the file you asked to see, because :trust takes the file under the cursor.
for _, file in ipairs { "src/cart.ts", false } do
  file = file or nil
  assert(not has_run("i", nil, file), "it ran after ignore")
  assert(not has_run("v", ":trust<CR>", file), "it ran before it was trusted")
  assert(has_run(nil, nil, file), "it did not run after it was trusted")
  vim.fn.delete(project .. "/trace")
  home = lab.new_home()
end
print "ok   .nvim-config.lua"

-- A workspace of packages gets one server of each kind, not one for each package.
local workspace = vim.uv.fs_realpath(lab.new_project())
write(workspace .. "/package-lock.json", "{}\n")
for _, name in ipairs { "one", "two" } do
  local package = workspace .. "/packages/" .. name
  vim.fn.mkdir(package .. "/src", "p")
  write(package .. "/package.json", '{ "name": "' .. name .. '", "dependencies": { "tailwindcss": "^4" } }\n')
  write(package .. "/tsconfig.json", '{ "compilerOptions": { "strict": true, "jsx": "preserve" }, "include": ["src"] }\n')
  write(package .. "/src/view.tsx", "export const " .. name .. ' = <div className="flex" />;\n')
end
local kinds = { TypeScript = "method = 'textDocument/inlayHint'", Tailwind = "name = 'tailwindcss'" }
local function both_serve(package)
  local here = {}
  for _, kind in pairs(kinds) do
    here[#here + 1] = "#vim.lsp.get_clients { bufnr = 0, " .. kind .. " } == 1"
  end
  return "vim.fn.expand '%:p:h:h:t' == '" .. package .. "' and " .. table.concat(here, " and ")
end
local child = lab.start(workspace, "packages/one/src/view.tsx")
child:wait_for(both_serve "one", 15000)
child:input ":edit packages/two/src/view.tsx<CR>"
child:wait_for(both_serve "two", 15000)
local roots = {}
for name, kind in pairs(kinds) do
  local clients = "vim.lsp.get_clients { " .. kind .. " }"
  roots[name] = child:lua("return vim.tbl_map(function(client) return client.root_dir end, " .. clients .. ")")
end
child:stop()
for name, folders in pairs(roots) do
  assert(#folders == 1 and folders[1] == workspace, "the " .. name .. " servers started in " .. vim.inspect(folders))
  print("ok   one " .. name .. " server for a workspace")
end
print "All files are right"
