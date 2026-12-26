-- The workspace, when the package of the file or one above it uses Tailwind. One server for all packages:
-- it builds the design system of each CSS entry file, and a .nvim-config.lua can give it one file for all of them
-- with tailwindCSS.experimental.configFile.
local function find_root(buf)
  local folder = vim.fs.dirname(vim.api.nvim_buf_get_name(buf))
  for _, path in ipairs(vim.fs.find("package.json", { path = folder, upward = true, limit = math.huge })) do
    if table.concat(vim.fn.readfile(path)):find('"@?tailwindcss["/]') then
      return require("hoc.typescript").root(buf)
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
