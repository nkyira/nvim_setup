# AGENTS.md

This repository is a personal Neovim configuration written in Lua. This file
is the map for future agents working on it.

## Quick facts

- Entry point: `init.lua`
- Plugin manager: `lazy.nvim`
- Leader: `<Space>`
- Local leader: `\`
- Config modules live under `lua/nkyira/`
- Shell helpers live under `bin/`
- LSP servers (enabled only if executable on PATH): `clangd`, `rust_analyzer`, `ts_ls`, `lua_ls`, `pyright` (Python fallbacks: `basedpyright`, `ruff`, `pylsp`)
- Colorscheme: `tokyonight-night`

## Load order

`init.lua` does the following, in order:

1. Bootstraps `lazy.nvim` into `stdpath("data")/lazy/lazy.nvim`.
2. Sets `mapleader`, `maplocalleader`, `clipboard=unnamedplus`, disables netrw
   so Oil handles directories, and prepends `~/.local/bin`/`~/.cargo/bin` to
   `PATH`.
3. Configures plugins with `require("lazy").setup({...})`.
4. Configures native LSP, enabling only servers whose binary exists on `PATH`
   (`pyright` -> `basedpyright` -> `ruff` -> `pylsp` for Python).
5. Configures diagnostics and buffer-local LSP maps in `LspAttach` (via
   `nkyira.lsp`).
6. Applies `tokyonight-night`.
7. Configures `nvim-cmp`.
8. Loads `nkyira.keymaps`, then `nkyira.settings`.

`settings.lua` loads last, so its black-background highlight overrides win over
the colorscheme.

## File map

| Path | Purpose |
| --- | --- |
| `init.lua` | Bootstrap, plugins, LSP, diagnostics, cmp, module loading |
| `DEPENDENCIES.md` | External tools and per-plugin dependencies |
| `lua/nkyira/settings.lua` | Options, terminal `<Esc>` mapping, black highlight backgrounds |
| `lua/nkyira/keymaps.lua` | All normal/visual mappings; requires the feature modules |
| `lua/nkyira/comments.lua` | Filetype-aware comment/uncomment engine (`<leader>7`) |
| `lua/nkyira/terminal.lua` | Floating terminal (`<leader>t`) and RPC file opener |
| `lua/nkyira/cheatsheet.lua` | Floating keymap cheatsheet (`<leader>k`) |
| `lua/nkyira/git.lua` | Git maps: gitsigns hunks/blame, diffview, Telescope pickers (`<leader>g*`) |
| `lua/nkyira/lsp.lua` | Shared LSP keymap definitions and buffer-attach helper |
| `lua/nkyira/compile.lua` | Generate `compile_commands.json` for clangd (`<leader>cb`) |
| `bin/e` | Shell helper: open file in main window; also dispatches `sp`/`vs` |
| `bin/sp` | Symlink to `bin/e`; horizontal split action |
| `bin/vs` | Symlink to `bin/e`; vertical split action |

## Keymap reference

### Core

| Key | Mode | Action |
| --- | --- | --- |
| `<leader>w` | n | save |
| `<leader>q` | n | quit |
| `<leader>Q` | n | force quit |
| `<leader>v` | n | vertical split |
| `<leader>s` | n | horizontal split |
| `<leader><Tab>` | n | next buffer |
| `<leader><S-Tab>` | n | previous buffer |
| `<Tab>` | n | next window |
| `<A-j>` / `<A-k>` | n | move line down/up, reindent |
| `<A-j>` / `<A-k>` | x | move selection down/up, keep selection |

### Files / search / LSP

| Key | Mode | Action |
| --- | --- | --- |
| `<leader>cp` | n | copy absolute file path |
| `<leader>cd` | n | cd to current file's directory |
| `<leader>cb` | n | generate `compile_commands.json` (bear/compiledb) and restart clangd |
| `-` | n | open Oil file explorer |
| `<leader>ff` | n | Telescope find files |
| `<leader>fg` | n | Telescope live grep |
| `<leader>fb` | n | Telescope buffers |
| `<leader>fh` | n | Telescope help tags |
| `<leader>fw` | n | Telescope grep word under cursor |
| `<leader>fs` | n | Telescope LSP document symbols |
| `<leader>fk` | n | Telescope keymaps |
| `<leader>h` | n | line diagnostics float |
| `<leader>mp` | n | toggle Markdown preview |
| `gd` | n | LSP definition |
| `gr` | n | LSP references |
| `gI` | n | LSP implementation |
| `K` | n | LSP hover |
| `<leader>rn` | n | LSP rename |
| `<leader>ca` | n | LSP code action |
| `<leader>lf` | n | LSP format buffer |
| `<leader>d` | n | line diagnostics |
| `[d` / `]d` | n | previous/next diagnostic |

### Features

| Key | Mode | Action |
| --- | --- | --- |
| `<leader>7` | n | toggle comment (block if inside `/* */`, else line comment) |
| `<leader>7` | x | comment selected lines using filetype syntax |
| `<leader>t` | n | toggle floating terminal |
| `<leader>k` | n | toggle floating keymap cheatsheet |
| `<leader>uh` | n | clear search highlights |
| `<leader>uw` | n | toggle wrap |
| `<leader>us` | n | toggle spell |
| `<leader>un` | n | toggle line numbers |

### Git

| Key | Mode | Action |
| --- | --- | --- |
| `[c` / `]c` | n | previous/next git hunk |
| `<leader>gs` | n | stage hunk |
| `<leader>gr` | n | reset hunk |
| `<leader>gp` | n | preview hunk |
| `<leader>gb` | n | toggle line blame |
| `<leader>gD` | n | diff this buffer |
| `<leader>gv` | n | open diffview |
| `<leader>gV` | n | close diffview |
| `<leader>gh` | n | file history (diffview) |
| `<leader>gH` | n | repo history (diffview) |
| `<leader>gf` | n | Telescope git files |
| `<leader>gc` | n | Telescope git commits |
| `<leader>gB` | n | Telescope git branches |
| `<leader>gt` | n | Telescope git status |

`<Esc>` (buffer-local) closes diffview tabs (`DiffviewClose`), gitsigns
diff-mode tabs (`tabclose`), and floating `diff` previews (`preview_hunk`).

### Important prefix note

`<leader>c` is a **prefix**, not the comment key. It owns `ca`, `cp`, and `cd`.
Commenting is `<leader>7`. Do not add an exact `<leader>c` mapping or the `c*`
group will lose responsiveness.

`<leader>f` is free (LSP format was moved to `<leader>lf`) so the Telescope
`f*` mappings resolve immediately.

## Comment engine (`lua/nkyira/comments.lua`)

Mapped as `<leader>7`.

- Visual mode wraps the selected lines using the filetype syntax.
- Normal mode:
  - If the cursor is inside a block comment, remove the block delimiters.
  - Otherwise, toggle the filetype line comment at the start of the line.
- Syntax is derived from `vim.bo.commentstring` and `vim.bo.comments`:
  - C/Rust/CSS-like filetypes use `/* ... */`.
  - HTML uses `<!-- ... -->`.
  - Python/shell/Lua fall back to line comments (`#`, `--`, etc.).
  - Block-only filetypes (CSS/HTML) wrap the line in a block comment.
- `/*!` and `/**` doc comments are deliberately left untouched.
- Multi-line block comments are detected by scanning up/down, stopping at line
  comments or opposing delimiters.
- Single-line block comments remove one space around the delimiters; multiline
  comments remove generated delimiter-only lines.

## Floating terminal (`lua/nkyira/terminal.lua`)

Mapped as `<leader>t`.

- Opens an 80% x 80% centered floating terminal with rounded border.
- The terminal buffer is reused across toggles (`bufhidden=hide`).
- `<Esc>` behavior:
  - terminal insert mode: leave insert mode, stay in the float
  - normal mode in the float: close the float
- `on_exit` closes the float and resets the buffer, so the next `<leader>t`
  starts a fresh shell instead of reopening `[Process exited]`.
- `VimResized` re-centers/resizes the float.
- Terminal jobs receive:
  - `PATH` prepended with the repo's `bin/` directory
  - `NVIM` set to the current server address
- `main_win` is recorded when the terminal opens and is the default target for
  files opened from the shell.
- `open_base64(encoded, action)` decodes a newline-separated list of paths and
  opens each one in `main_win` (or a fallback non-floating window).
  - `action` is `edit`, `split`, or `vsplit`
  - a trailing `:<digits>` jumps to that line (`normal! <line>Gzz`)
- Terminal float border/shadow backgrounds are forced black by
  `settings.lua` (`FloatBorder`, `FloatShadow`, `FloatShadowThrough`).

## Shell helpers (`bin/`)

Available only inside the floating terminal because `PATH` is prepended there.

```sh
e  path[:line]   # open in the main window
sp path[:line]   # horizontal split
vs path[:line]   # vertical split
```

How it works:

1. `bin/e` derives the action from its own name (`e`/`sp`/`vs`).
2. Resolves each argument against `$PWD`.
3. Emits the absolute paths newline-separated and base64-encodes the payload.
4. Calls the running server with a minimal client:
   `nvim -u NONE --headless --server "$NVIM" --remote-expr ...`
5. Captures output so `vim.NIL` is hidden; real errors are printed to stderr.

Notes:

- `bin/sp` and `bin/vs` are symlinks to `bin/e`.
- The helpers require `base64` and `nvim` in `PATH`.
- A pre-existing shell alias/function named `e`, `sp`, or `vs` takes precedence.
- `bin/e` is POSIX `sh`.

## Cheatsheet (`lua/nkyira/cheatsheet.lua`)

Mapped as `<leader>k`.

- Opens a centered floating window with `title = " Keymaps "`.
- Collects:
  - leader-prefixed global mappings
  - `<A-j>` / `<A-k>`
  - `<Tab>`
  - buffer-local mappings with a description
  - all LSP keymaps from `lua/nkyira/lsp.lua`, always (even with no server
    attached)
- Groups by Normal, Visual, Terminal, and LSP / Buffer.
- Uses each mapping's `desc` when present; otherwise cleans the RHS.
- `<Esc>` closes it; `<leader>k` toggles it.

When adding new mappings, include a `desc` so the cheatsheet stays readable.

## Plugins

Configured in `init.lua`:

- `nvim-treesitter/nvim-treesitter` (installed; no custom setup here)
- `neovim/nvim-lspconfig` (native LSP API is used for setup)
- `nvim-telescope/telescope.nvim`
- `lewis6991/gitsigns.nvim`
- `sindrets/diffview.nvim` (depends on `nvim-lua/plenary.nvim`)
- `stevearc/oil.nvim` (replaces netrw for directory buffers; mapped to `-`)
- `iamcco/markdown-preview.nvim`
- `hrsh7th/nvim-cmp` + `cmp-nvim-lsp`, `cmp-buffer`, `cmp-path`
- `folke/tokyonight.nvim`

`lazy-lock.json` pins plugin revisions.

## Conventions and gotchas

- Use `vim.keymap.set` with `{ noremap = true, silent = true, desc = ... }`.
- Keep leader groups conflict-free:
  - `c*` is copy/cd/code-action
  - `f*` is Telescope
  - `u*` is UI toggles
  - `t` is the terminal
- `settings.lua` overrides colors with `vim.cmd("highlight ... guibg=#000000")`.
  Add new float backgrounds there if needed.
- `settings.lua` sets a global `tnoremap <Esc> <C-\><C-n>`; `terminal.lua`
  overrides `<Esc>` buffer-locally, so the float does not use the global mapping.
- The terminal module computes `bin/` from its own file path
  (`lua/nkyira/terminal.lua` -> repo root). Do not hardcode `~/.config`.
- `bin/e` suppresses `vim.NIL` by capturing the remote call's output. Preserve
  that behavior.
- Clipboard copy sets the unnamed register always, and `+` only when
  `has("clipboard") == 1`.
- When adding or changing mappings, update the keymap table above and include a
  `desc` so the `<leader>k` cheatsheet stays readable.
- `init.lua` bootstraps `lazy.nvim` over the network on first run. For headless
  checks, avoid running `init.lua`; load modules with `-u NONE` and `rtp`.

## Verification

There is no in-repo test runner. Useful checks:

```sh
# Lua syntax / module load
nvim --headless -u NONE --cmd "set rtp+=/workspace" \
  "+lua assert(loadfile('init.lua')); require('nkyira.keymaps'); require('nkyira.settings'); print('load ok')" +q

# Shell helper syntax
sh -n bin/e
```

The heavier checks used during development were headless end-to-end scripts
that start a server with `--listen`, open the terminal module, and exercise
`e`/`sp`/`vs`, line jumps, resize, and shell-exit cleanup. Keep those checks in
mind when changing `terminal.lua` or `bin/e`.
