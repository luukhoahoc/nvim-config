<div align="center">

# nvim-config

**One key for what you do all day**

Lưu Khoa Học's Neovim, for TypeScript and C++ on Linux

[![Neovim 0.12+](https://img.shields.io/badge/Neovim-0.12%2B-76946A?style=for-the-badge&logo=neovim&logoColor=DCD7BA&labelColor=2A2A37)](https://neovim.io)
[![Last commit](https://img.shields.io/github/last-commit/luukhoahoc/nvim-config?style=for-the-badge&color=7E9CD8&labelColor=2A2A37)](https://github.com/luukhoahoc/nvim-config/commits/main)
[![License](https://img.shields.io/github/license/luukhoahoc/nvim-config?style=for-the-badge&color=957FB8&labelColor=2A2A37)](LICENSE)

[Features](#-features) ·
[Install](#-installation) ·
[Keys](#-keys) ·
[Languages](#-languages) ·
[Plugins](#-plugins) ·
[Troubleshooting](#-troubleshooting)

</div>

![The first screen, with recent files, projects and one key for each](docs/home.png)

| Search in files | Keys after Space |
|---|---|
| ![A search for user, with the file next to it](docs/search.png) | ![The groups of keys, at the lower right](docs/keys.png) |

## ✨ Features

- ⌨️ Keys you can guess: `Space` and one key for every day, `Space` and two letters for the rest
- 🏠 A first screen with the files and projects you were in, one key each
- 🔎 Files and text found while you type, with [fff.nvim](https://github.com/dmtrKovalenko/fff.nvim)
- 🧠 TypeScript and Tailwind servers that start once for a whole monorepo, not once for each package
- 🧹 The formatter and the linters of the project you are in, with nothing to set up
- 🤖 Coding agents next to your code, with [abnormal.nvim](https://github.com/luukhoahoc/abnormal.nvim)
- 🎨 Flat, transparent windows on [kanagawa](https://github.com/rebelot/kanagawa.nvim)
- 🧪 Tests that press the keys in a real Neovim and look at what happens

## 📋 Requirements

- Neovim 0.12 or newer
- git and [ripgrep](https://github.com/BurntSushi/ripgrep)
- A C compiler and the [tree-sitter command](https://github.com/tree-sitter/tree-sitter/blob/master/crates/cli/README.md), for the parsers
- A [Nerd Font](https://www.nerdfonts.com), for the icons

These are used when they are there: `fd` for all files, `lazygit`, `cspell`, and `bun`, `node`, `python3` or `g++` to run a file.

## 📦 Installation

Try it next to the config you have:

```sh
git clone https://github.com/luukhoahoc/nvim-config ~/.config/nvim-hoc
NVIM_APPNAME=nvim-hoc nvim
```

The first start downloads the plugins, at the versions in `lazy-lock.json`, and then the parsers.

<details>
<summary>Make it your config</summary>

<br>

Keep a copy of what you have, then clone it into its place:

```sh
mv ~/.config/nvim ~/.config/nvim.bak
mv ~/.local/share/nvim ~/.local/share/nvim.bak

git clone https://github.com/luukhoahoc/nvim-config ~/.config/nvim
nvim
```

</details>

<details>
<summary>Add the coding agents</summary>

<br>

The groups `a` and `j` belong to [abnormal.nvim](https://github.com/luukhoahoc/abnormal.nvim). They are only set when it is in this folder:

```sh
git clone https://github.com/luukhoahoc/abnormal.nvim ~/Work/open-sources/abnormal.nvim
```

Run `:Lazy update abnormal.nvim` once and start Neovim again. To keep it somewhere else, change the folder in `lua/hoc/plugins/agents.lua`.

</details>

<details>
<summary>Remove it</summary>

<br>

```sh
rm -rf ~/.config/nvim-hoc ~/.local/share/nvim-hoc ~/.local/state/nvim-hoc ~/.cache/nvim-hoc
```

</details>

## 🎹 Keys

1. The keys Neovim comes with keep their meaning.
2. What you do all day is `Space` and one key.
3. Everything else is `Space`, a letter for the group, and a letter for the action.

Press `Space` and wait to see them, or `Space fk` to search them.

### Every day

| Key | Action |
|---|---|
| `Space Space` | Find files |
| `Space /` | Search in files, or search for the selection |
| `Space ,` | Open files |
| `Space .` | Recent files |
| `Space Tab` | Last file |
| `Space '` | Last search again |
| `Space e` or `-` | Folder of this file. Change it like text, save to apply |
| `Space q` | Quit |
| `Ctrl-s` | Save |
| `Ctrl-/` | Terminal |
| `Ctrl-h` `j` `k` `l` | Window next to this one |
| `s` | Jump to text |
| `S` | Select by syntax |
| `Ctrl-Alt-d` | One more cursor at the next match |
| `jk` or `jj` | Leave Insert mode |

### Groups

<details>
<summary><code>Space f</code> find</summary>

<br>

| Key | Action |
|---|---|
| `Space fa` | All files, ignored ones too |
| `Space fw` | Word under the cursor |
| `Space fs` `Space fS` | Symbols of the file, of the project |
| `Space fd` | Problems |
| `Space ft` | Todo comments |
| `Space fh` | Help |
| `Space fk` | Keys |
| `Space fc` | Files of this config |
| `Space fr` | Find and replace |

</details>

<details>
<summary><code>Space g</code> git</summary>

<br>

| Key | Action |
|---|---|
| `Space gg` | Lazygit |
| `Space go` | Switch branch |
| `Space gc` | Changed files |
| `Space gl` | Commits of this file |
| `Space gb` | Who changed this line |
| `Space gs` | Stage this change |
| `Space gr` | Undo this change |
| `Space gd` | Show the old text |

</details>

<details>
<summary><code>Space c</code> code</summary>

<br>

| Key | Action |
|---|---|
| `Space cf` | Format |
| `Space ct` | Check types |
| `Space cd` | Write a doc comment |
| `Space cr` | Refactor |
| `Space cp` | Print this variable |
| `Space cc` | Remove the prints |

</details>

<details>
<summary><code>Space t</code> test and <code>Space r</code> run</summary>

<br>

| Key | Action |
|---|---|
| `Space tt` | Nearest test |
| `Space tf` | Tests of this file |
| `Space ta` | All tests of this package |
| `Space tl` | Last test again |
| `Space ts` | List of tests |
| `Space to` | Output of this test |
| `Space tw` | Watch this file |
| `Space tx` | Stop |
| `Space rr` | Run this file or the selection |
| `Space rt` | Pick a task |
| `Space rl` | Last task again |
| `Space ro` | List of tasks |

</details>

<details>
<summary><code>Space x</code> problems and <code>Space b</code> buffer</summary>

<br>

| Key | Action |
|---|---|
| `Space xx` | Problems of the project |
| `Space xb` | Problems of this file |
| `Space xq` | Quickfix list |
| `Space xt` | Todo comments |
| `Space bd` | Close this file |
| `Space bo` | Close the other files |

</details>

<details>
<summary><code>Space u</code> switch</summary>

<br>

| Key | Action |
|---|---|
| `Space uf` | Format on save |
| `Space uw` | Wrap lines |
| `Space us` | Spelling |
| `Space uh` | Type hints |
| `Space uz` | Focus on one window |
| `Space um` | Rendered markdown |
| `Space un` | Earlier messages |
| `Space up` | Plugins |

</details>

<details>
<summary><code>Space a</code> agent and <code>Space j</code> abnormal</summary>

<br>

| Key | Action |
|---|---|
| `Space aa` | Open or leave the agents |
| `Space an` | Next session that needs you |
| `Space as` | Send this place or the selection |
| `Space af` | Send this file |
| `Space ad` | Send the problems of this file |
| `Space ap` | Ready-made prompts |
| `Space j` | [The keys of abnormal.nvim](https://github.com/luukhoahoc/abnormal.nvim#-keys) |

</details>

<details>
<summary>Neovim's own</summary>

<br>

| Key | Action |
|---|---|
| `gd` `grr` `gri` `grt` | Definition, references, implementations, type |
| `K` | Documentation |
| `grn` | Rename |
| `gra` | Quick fix |
| `]d` `]h` `]b` `]q` | Next problem, change, buffer, quickfix entry. With `[` the one before |
| `an` `in` | In Visual mode, a larger or smaller piece of syntax |

</details>

## 🧠 Languages

A language server starts when its program is installed. Nothing is downloaded for you.

| Language | Server | Formatter |
|---|---|---|
| TypeScript, JavaScript | `vtsls`, or the project's own from TypeScript 7 | oxfmt, biome or prettier |
| CSS, Tailwind | `tailwindcss-language-server` | oxfmt, biome or prettier |
| JSON | `vscode-json-language-server` | oxfmt, biome or prettier |
| C, C++ | `clangd` | clang-format |
| Go | `gopls` | goimports or gofmt |
| Rust | `rust-analyzer` | rustfmt |
| Python | `ty`, `ruff` | ruff |
| Lua | `lua-language-server` | stylua |

`vscode-eslint-language-server`, oxlint and biome report problems too. The last two start only in projects that have a config for them, as cspell does for spelling.

TypeScript 7 starts faster and takes less memory than `vtsls`. In those projects `gra` has fixes but no refactors.

### Settings of one project

A project can have a `.nvim-config.lua`, which runs when Neovim starts in its folder:

```lua
-- Build the design system once, from one app
vim.lsp.config("tailwindcss", {
  settings = { tailwindCSS = { experimental = { configFile = "apps/web/src/index.css" } } },
})
```

Neovim asks before it runs a file it has not seen, and again when the file has changed. Press `v` to read it, then `:trust`, and start Neovim again.

## 🧩 Plugins

[lazy.nvim](https://github.com/folke/lazy.nvim) loads them, most only when you use them.

<details>
<summary>What does what</summary>

<br>

| For | Plugins |
|---|---|
| Finding | [fff.nvim](https://github.com/dmtrKovalenko/fff.nvim), [mini.pick](https://github.com/nvim-mini/mini.nvim), [flash.nvim](https://github.com/folke/flash.nvim), [grug-far.nvim](https://github.com/MagicDuck/grug-far.nvim), [oil.nvim](https://github.com/stevearc/oil.nvim) |
| Writing | [blink.cmp](https://github.com/saghen/blink.cmp), [mini.nvim](https://github.com/nvim-mini/mini.nvim), [multicursor.nvim](https://github.com/jake-stewart/multicursor.nvim), [neogen](https://github.com/danymat/neogen), [refactoring.nvim](https://github.com/ThePrimeagen/refactoring.nvim), [ts-comments.nvim](https://github.com/folke/ts-comments.nvim) |
| Syntax | [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter), [nvim-treesitter-textobjects](https://github.com/nvim-treesitter/nvim-treesitter-textobjects) |
| Formatting and problems | [conform.nvim](https://github.com/stevearc/conform.nvim), [nvim-lint](https://github.com/mfussenegger/nvim-lint), [trouble.nvim](https://github.com/folke/trouble.nvim), [todo-comments.nvim](https://github.com/folke/todo-comments.nvim), [ts-error-translator.nvim](https://github.com/dmmulroy/ts-error-translator.nvim) |
| Tests and tasks | [neotest](https://github.com/nvim-neotest/neotest) with Vitest, [overseer.nvim](https://github.com/stevearc/overseer.nvim) |
| Looks | [kanagawa.nvim](https://github.com/rebelot/kanagawa.nvim), [which-key.nvim](https://github.com/folke/which-key.nvim), [noice.nvim](https://github.com/folke/noice.nvim), [render-markdown.nvim](https://github.com/MeanderingProgrammer/render-markdown.nvim), [no-neck-pain.nvim](https://github.com/shortcuts/no-neck-pain.nvim) |
| Sessions | [persistence.nvim](https://github.com/folke/persistence.nvim) |
| Agents | [abnormal.nvim](https://github.com/luukhoahoc/abnormal.nvim) |

</details>

<details>
<summary>Where things are</summary>

<br>

```text
init.lua              what is loaded, in order
lsp/                  one file for each language server
lua/hoc/
├── plugins/          the plugins, with their keys next to them
├── keymaps.lua       keys that need no plugin
├── options.lua       options of Neovim
├── home.lua          the first screen
├── lsp.lua           which language servers start
├── project.lua       .nvim-config.lua
└── look.lua          colours and the statusline
tests/                presses the keys, opens and saves files
```

</details>

## 🩹 Troubleshooting

<details>
<summary>A plugin did not download on the first start</summary>

<br>

lazy.nvim takes a plugin that failed out of `lazy-lock.json`. Bring the file back, then install the versions in it:

```sh
git -C ~/.config/nvim-hoc checkout lazy-lock.json
NVIM_APPNAME=nvim-hoc nvim "+Lazy restore"
```

</details>

<details>
<summary>There are no colours in the code</summary>

<br>

The parsers are missing. They need a C compiler and the `tree-sitter` command. `:checkhealth nvim-treesitter` says what is not there.

</details>

<details>
<summary>A language server does not start</summary>

<br>

Neovim must be able to find its program. `:checkhealth vim.lsp` lists the servers that are on and the ones that run in this file.

</details>

<details>
<summary>The icons are boxes</summary>

<br>

Set your terminal to a [Nerd Font](https://www.nerdfonts.com).

</details>

## 🧪 Tests

```sh
nvim -l tests/keys.lua              # presses the keys and looks at what happens
nvim -l tests/keys.lua "Space g"    # only the keys that start like this
nvim -l tests/files.lua             # opens, changes and saves files
```

They need the plugins and the programs above, and download vitest, typescript and oxfmt into the cache on the first run. The keys of abnormal.nvim are only pressed when it is there.

## 💛 Acknowledgements

I learned my way around Neovim with [tiny-nvim](https://github.com/jellydn/tiny-nvim) by Dung Huynh Duc, and found many of these plugins there. `lua/hoc/clipboard.lua` comes from the Neovim config of [Omarchy](https://github.com/basecamp/omarchy).

## 📄 License

[MIT](LICENSE). `lua/hoc/clipboard.lua` has [its own notice](LICENSE-omarchy).
