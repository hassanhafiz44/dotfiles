# Neovim config cheat sheet

Neovim 0.13, plugins via the built-in `vim.pack`. Leader is `<Space>`: press it and
wait, which-key lists everything (`<leader>sk` searches all keymaps).

## Commands

| Command | Does |
|---|---|
| `:packupdate` | review and apply plugin updates (`:write` to confirm) |
| `:Mason` | install / update language servers and formatters |
| `:DockerLspBuild [go\|node\|rust]` | rebuild the language-server Docker images, then `:restart` |
| `:checkhealth` / `<leader>cl` | diagnose problems / LSP info |
| `:messages` or `g<` | message history pager (ui2) |

## Keys (leader = Space)

| Keys | Action |
|---|---|
| `<leader><space>` `ff` `fr` `fc` `,` `/` `:` | smart find, files, recent, config files, buffers, grep, command history |
| `<leader>e` | file explorer |
| `<leader>sw sb sh sk sc sd sD sm su sr` | grep word, buffer lines, help, keymaps, commands, diagnostics, buffer diagnostics, marks, undo, resume |
| `gd gD grr gri grt` | definition, declaration, references, implementations, type definition |
| `<leader>ss` `<leader>sS` | document / workspace symbols |
| `K` `grn` `gra` | hover, rename, code action (also `<leader>cr`, `<leader>ca`) |
| `<leader>cf` | format (format on save is on) |
| `<leader>cd` | line diagnostics float; `[d` `]d` jump |
| `<leader>cw` | add the word under the cursor to the dictionary (only where harper-ls is attached) |
| `<leader>xq` | diagnostics to quickfix |
| `<leader>gs gl gb gB` | git status, log, branches, open in browser (`gg` lazygit, once installed) |
| `]h` `[h` `<leader>hs hr hS hR hp hb hB hd` | hunks: next / previous, stage, reset, stage / reset buffer, preview, blame line / buffer, diff |
| `<leader>bd` `<leader>bo` | delete buffer / other buffers |
| `<S-h>` `<S-l>` | previous / next buffer |
| `<C-h/j/k/l>` `<C-arrows>` `<leader>-` `<leader>\|` | window move / resize / split |
| `<C-/>` | floating terminal: show / hide, the shell keeps running (`<Esc><Esc>` leaves terminal mode) |
| `]]` `[[` | next / previous reference of the word (in LSP buffers) |
| `<leader>n` `<leader>un` | notification history / dismiss |
| `sa` `sd` `sr` | surround add / delete / replace (mini.surround) |
| `<C-s>` `<leader>qq` | save / quit all |

## Toggles (`<leader>u`)

which-key shows whether each toggle is on or off; switching shows a notification.

| Keys | Toggles |
|---|---|
| `uw` | line wrap |
| `uh` | inlay hints |
| `uf` | format on save |
| `ug` | grammar and spelling check (harper-ls) |
| `us` | built-in `'spell'` (off by default, harper replaces it) |
| `um` | markdown rendering in the current buffer (render-markdown.nvim) |
| `ud` | diagnostics |
| `uC` | colorscheme picker |

## Completion (blink.cmp)

`<Tab>` / `<CR>` / `<C-y>` accept, `<C-n>` `<C-p>` select, `<C-e>` close, `<C-space>`
open / docs. With no menu, `<Tab>` jumps snippet placeholders.

## How languages work: host Mason vs Docker

| Language | Server(s) | Formatter | Runs in |
|---|---|---|---|
| Lua | lua_ls | stylua | Mason (host) |
| Python | basedpyright (types), ruff (lint, imports) | ruff | Mason (host) |
| Bash / sh | bashls + shellcheck | shfmt | Docker `node` |
| JSON, JSONC | jsonls + SchemaStore | the server (prettier if installed) | Docker `node` |
| YAML (workflows, compose) | yamlls + SchemaStore | yamlfmt (prettier if installed) | Docker `node` |
| HTML, CSS, SCSS | html, cssls (+ tailwindcss) | the server (prettier if installed) | Docker `node` |
| Dockerfile, compose | docker_language_server | none | Mason (host) |
| TOML, Markdown | taplo, marksman | prettier (md, if installed) | Mason (host) |
| TS/JS, PHP | ts_ls, eslint, tailwindcss, intelephense | prettier, pint | Docker `node` |
| Go, Rust | gopls, rust_analyzer | goimports / gofmt, rustfmt | Docker `go`, `rust` |

Tools that ship as a prebuilt binary or pip package (basedpyright, ruff,
docker-language-server, harper-ls, stylua, shfmt, yamlfmt) are installed by Mason on
the host. Servers whose toolchain is missing on the host (npm, go, cargo) run in a
Docker container through `docker/lsp`. The container starts with the first file of that
language and is removed when Neovim exits. After editing a `docker/<lang>/Dockerfile`
run `:DockerLspBuild <lang>` and `:restart`. Compose files get the `yaml.docker-compose`
filetype from `lua/config/filetypes.lua`.

## English grammar and spelling

harper-ls checks Markdown, git commit messages, text files and comments in code (Lua,
Python, shell, Go, Rust, PHP, C, TOML, HTML, JS/TS). Findings are hint-level
undercurls with no end-of-line text, so they stay quiet next to real errors.

- `gra` / `<leader>ca` on a finding: fix it, or add the word to the user dictionary.
- `<leader>cw`: add the word under the cursor to `spell/harper.txt` right away. The file
  is one word per line and lives in this config, so it travels with the dotfiles.
- "Add to workspace dictionary" writes `.harper-dictionary.txt` in the project root.
- `<leader>ug` turns the check off and on.
- Style rules that were mostly noise (sentence capitalization, split words, title case,
  ...) are off. Very large Markdown files (over ~120 KB) are skipped by harper.
- Dialect (American by default) and noisy rules: `english_dialect` and `linters` in
  `lua/plugins/lsp.lua`. Options: American, British, Australian, Canadian, Indian.

## Floating windows

One border style for everything: `vim.o.winborder` and `vim.o.pumborder` in
`lua/config/options.lua` (`rounded`). blink.cmp, snacks, mason, gitsigns, LSP hover and
diagnostic floats follow it; which-key reads it at startup, so `:restart` after
changing it. Border / title colors are set in `lua/plugins/ui.lua` (tokyonight).
The message and cmdline UI is the experimental ui2 (end of `options.lua`; delete the
`pcall(...)` line to go back to the classic cmdline). `cmdheight` is 1: setting it to
0 looks cleaner but hides the "recording @q" indicator.

## Updating

- Plugins: `:packupdate`, review, `:write`. Versions are pinned in `nvim-pack-lock.json`.
- Language servers and formatters: `:Mason`, then `U` to update all.
- Docker servers: `:DockerLspBuild` (pulls fresh base images), then `:restart`.
