return {
  cmd = { "clangd", "--clang-tidy", "--header-insertion=never" },
  filetypes = { "c", "cpp" },
  root_markers = { ".clangd", "compile_commands.json", ".git" },
  init_options = { fallbackFlags = { "-std=c++17" } },
}
