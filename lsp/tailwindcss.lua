-- The nearest package, when it or a package above it uses Tailwind.
local function find_root(buf)
  local folder = vim.fs.dirname(vim.api.nvim_buf_get_name(buf))
  local packages = vim.fs.find("package.json", { path = folder, upward = true, limit = math.huge })
  for _, path in ipairs(packages) do
    if table.concat(vim.fn.readfile(path)):find('"@?tailwindcss["/]') then
      return vim.fs.dirname(packages[1])
    end
  end
end

return {
  cmd = { "tailwindcss-language-server", "--stdio" },
  filetypes = { "css", "html", "javascriptreact", "scss", "typescriptreact" },
  root_dir = function(buf, on_dir)
    local root = find_root(buf)
    if root then
      on_dir(root)
    end
  end,
  settings = {
    tailwindCSS = { classAttributes = { "class", "className", "classNames" }, classFunctions = { "clsx", "cn", "cva", "twMerge" } },
  },
}
