# nvim-config

Lưu Khoa Học's Neovim, for TypeScript and C++ on Linux. Flat windows on kanagawa, one key for what you do all day, and tests that press the keys.

![The first screen, with recent files, projects and one key for each](docs/home.png)

| Search in files | Keys after Space |
|---|---|
| ![A search for user, with the file next to it](docs/search.png) | ![The groups of keys, at the lower right](docs/keys.png) |

## Install

You need Neovim 0.12, git, [ripgrep](https://github.com/BurntSushi/ripgrep), a C compiler, the [tree-sitter command](https://github.com/tree-sitter/tree-sitter/blob/master/crates/cli/README.md) and a [Nerd Font](https://www.nerdfonts.com).

This keeps it next to the config you have:

    git clone https://github.com/luukhoahoc/nvim-config ~/.config/nvim-hoc
    NVIM_APPNAME=nvim-hoc nvim

The first start downloads the plugins, at the versions in lazy-lock.json, and the parsers. To make it your config, clone it to ~/.config/nvim instead.

The groups a and j below belong to [abnormal.nvim](https://github.com/luukhoahoc/abnormal.nvim), a workspace for coding agents. Clone it into ~/Work/open-sources to get those keys. Without it there, they are not set.

## Keys

The keys follow three rules:

1. The keys Neovim comes with keep their meaning.
2. What you do all day is Space and one key.
3. Everything else is Space, a letter for the group, and a letter for the action. Press Space and wait to see them.

### Every day

| Key | |
|---|---|
| Space Space | find files |
| Space / | search in files, or search for the selection |
| Space , and Space . | open files, recent files |
| Space Tab | last file |
| Space ' | last search again |
| Space e and - | folder of this file. Change it like text, save to apply |
| Space q | quit |
| Ctrl-s, Ctrl-/ | save, terminal |
| Ctrl-h j k l | window next to this one |
| s, S | jump to text, select by syntax |
| Ctrl-Alt-d | one more cursor at the next match |
| jk or jj | leave Insert mode |

### Groups

| Space and | |
|---|---|
| a agent | a open or leave, n next that needs you, s send this place or selection, f file, d problems, p ready-made prompts |
| j abnormal | the keys of abnormal.nvim |
| f find | a all files, w word, s and S symbols of the file and the project, d problems, t todo, h help, k keys, c config, r replace |
| g git | g lazygit, o switch branch, c changed files, l commits of this file, b blame, s stage, r undo, d old text |
| c code | f format, t types, d doc comment, r refactor, p print a variable, c remove the prints |
| t test | t nearest, f file, a package, l last, s list, o output, w watch, x stop |
| r run | r file or selection, t task, l last task, o tasks |
| x problems | x project, b file, q quickfix, t todo |
| b buffer | d close, o close the others |
| u switch | f format on save, w wrap, s spelling, z focus, m markdown, h type hints, n earlier messages, p plugins |

### Neovim's own

| Key | |
|---|---|
| gd, grr, gri, grt | definition, references, implementations, type |
| K, grn, gra | documentation, rename, quick fix |
| ]d ]h ]b ]q | next problem, change, buffer, quickfix entry. With [ the one before |
| an, in | in Visual mode, a larger or smaller piece of syntax |

## Programs

- Used when they are there: fd, lazygit, bun, node, python3, g++, cspell.
- Language servers start when they are installed: vtsls, vscode-eslint-language-server, vscode-json-language-server,
  tailwindcss-language-server, clangd, gopls, lua-language-server, ruff, ty, rust-analyzer. oxlint and biome start in
  projects that have a config for them. A project with TypeScript 7 gets the server of its own TypeScript, not vtsls:
  it starts faster and takes less memory, and g r a has fixes there but no refactors.
  The TypeScript and Tailwind servers start once for the whole workspace, in the folder of the lockfile.
- Formatters come from the project: oxfmt, biome or prettier. Others: clang-format, gofmt, rustfmt, stylua, ruff.

A project can have a .nvim-config.lua. Neovim asks before it runs one: view it, then :trust.

## Tests

    nvim -l tests/keys.lua     presses the keys of this config and looks at what happens
    nvim -l tests/files.lua    opens, changes and saves files

They need the plugins and the programs above, and download vitest, typescript and oxfmt into the cache on the first run. The keys of abnormal.nvim are only pressed when it is there.

## Thanks

I learned my way around Neovim with [tiny-nvim](https://github.com/jellydn/tiny-nvim) by Dung Huynh Duc, and found many of these plugins there. lua/hoc/clipboard.lua comes from the Neovim config of [Omarchy](https://github.com/basecamp/omarchy).

## License

[MIT](LICENSE). lua/hoc/clipboard.lua has [its own notice](LICENSE-omarchy).
