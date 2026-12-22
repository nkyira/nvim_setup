# Dependencies

External tools and plugin dependencies required by this Neovim config.

## System tools

| Tool | Needed by | Notes |
| --- | --- | --- |
| `git` | lazy.nvim bootstrap, gitsigns, diffview, Telescope git pickers | core |
| `curl` | lazy.nvim, nvim-treesitter (parser downloads) | |
| `tar` | nvim-treesitter (parser extraction) | |
| `tree-sitter` | nvim-treesitter | CLI used to build parsers |
| C compiler (`cc`/`gcc`/`clang`) | nvim-treesitter | to compile parsers |
| `make` | C/C++ compile DB | project build; used by `bear`/`compiledb` |
| `bear` or `compiledb` | clangd cross-file context | optional; generates `compile_commands.json` |
| `node` + `npm` (or `yarn`) | markdown-preview.nvim | runs its preview server |
| `ripgrep` (`rg`) | Telescope | `live_grep`, `grep_string` |
| `fd` | Telescope | optional; `find_files` falls back to `find` |
| `base64`, `nvim` | `bin/e` shell helper | used inside the floating terminal |

## Plugin-to-plugin

| Plugin | Depends on |
| --- | --- |
| `nvim-telescope/telescope.nvim` | `nvim-lua/plenary.nvim` |
| `sindrets/diffview.nvim` | `nvim-lua/plenary.nvim` |
| `hrsh7th/nvim-cmp` | `cmp-nvim-lsp`, `cmp-buffer`, `cmp-path` |
| `nvim-treesitter/nvim-treesitter` | system tools above |
| `iamcco/markdown-preview.nvim` | `node` |
| `lewis6991/gitsigns.nvim` | `git` |
| `stevearc/oil.nvim` | none (optional `nvim-web-devicons`, `trash-cli` for trash) |
| `folke/tokyonight.nvim` | none |
| `neovim/nvim-lspconfig` | LSP server binaries below |

## LSP server binaries

Enabled in `init.lua` only when the binary is found on `PATH` (installed
separately, no Mason):

| Server | Language | Install (example) |
| --- | --- | --- |
| `clangd` | C/C++ | system package manager or clangd release binary |
| `rust-analyzer` | Rust | `rustup component add rust-analyzer` |
| `typescript-language-server` (`ts_ls`) | TS/JS | npm user prefix (see below) |
| `lua-language-server` (`lua_ls`) | Lua | system package manager / release binary |
| `pyright` (`pyright-langserver`) | Python | npm user prefix; preferred |
| `basedpyright` / `ruff` / `pylsp` | Python | fallbacks; pip `--user` |

Python fallback order: `pyright` -> `basedpyright` -> `ruff` -> `pylsp`.

## School / no-sudo setup

The config prepends `~/.local/bin` and `~/.cargo/bin` to `PATH` and enables
only the LSP servers whose executable exists. For tools run from a normal
shell, also add this to your shell rc:

```sh
export PATH="$HOME/.local/bin:$PATH"
```

Requirements: Neovim >= 0.11, `git`, `curl`, `tar`, and a C compiler (already
available on the school machines). Install only what you need; Python and
C/C++ are covered below.

### Python + TypeScript/JS via npm (no sudo)

Point npm's global prefix at `~/.local` so binaries land in `~/.local/bin`:

```sh
npm config set prefix "$HOME/.local"
npm install -g pyright typescript typescript-language-server
```

### Python via pip (no sudo)

The school `pip` lives in a read-only pyenv (`/opt/pyenv/...`). Do not run
`pip install --upgrade pip` (it tries to modify `/opt`); use `--user` so
packages go under your home directory:

```sh
pip install --user ruff                 # Python LSP + formatter (fallback)
# or: pip install --user python-lsp-server
```

If plain `pip` refuses, try `python3 -m pip install --user <pkg>`.

### C/C++ clangd (GitHub release)

Download the latest `clangd-linux-*.zip` from
https://github.com/clangd/clangd/releases, then extract it and copy **both**
`bin/` and `lib/clang/` into `~/.local` (clangd needs its bundled builtin
headers such as `stddef.h` from `lib/clang/<version>/include/`):

```sh
python3 -m zipfile -e /tmp/clangd.zip /tmp/clangd
cp -r /tmp/clangd/clangd_*/. ~/.local/
ls ~/.local/lib/clang/*/include/stddef.h   # must exist
```

Copying only `bin/clangd` leaves `lib/clang` behind and causes
`stddef.h`/`'stdlib.h' file not found` diagnostics. `--query-driver` in
`init.lua` (`/usr/bin/*,/usr/local/bin/*`) additionally lets clangd query the
project compiler for system include paths; extend that glob if your compiler
lives elsewhere (e.g. a cross-compiler under `/opt`).

### C/C++ project context (`compile_commands.json`)

clangd uses `compile_commands.json` for include paths, defines, and cross-file
indexing; without it clangd only sees the current file (e.g. reports missing
prototypes/implicit declarations). In Neovim, `<leader>cb` runs
`bear -- make` if `bear` exists, otherwise `compiledb make`, in the project
root (nearest `Makefile`), then restarts clangd.

On school, install `compiledb` via pip:

```sh
pip install --user compiledb
# then open a C project in Neovim and press <leader>cb
```

Home: existing `bear -- make` works (or use `<leader>cb`).

### ripgrep (required for Telescope live grep)

Download the latest `ripgrep-*-x86_64-unknown-linux-musl.tar.gz` from
https://github.com/BurntSushi/ripgrep/releases, extract `rg`, and put it in
`~/.local/bin`. `fd` is optional (`find_files` works without it).

### Optional servers

- Rust: run
  `curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y`
  (installs into `~/.cargo/bin`), then `rustup component add rust-analyzer`.
- Lua: download a `lua-language-server` release from GitHub, extract it, and
  link its `bin/lua-language-server` into `~/.local/bin`.
- nvim-treesitter parsers: optional; needs the `tree-sitter` CLI (download a
  release binary into `~/.local/bin`) plus the C compiler.

### Verify

```sh
command -v pyright-langserver clangd rg compiledb
nvim --version   # needs >= 0.11
```

In Neovim, `:checkhealth vim.lsp` lists only the servers found on `PATH`.

## Notes

- LuaRocks support is disabled (`rocks = { enabled = false }`), so no `luarocks`/`hererocks` is needed.
- Node/Perl/Ruby/Python providers are disabled in `settings.lua`; no `pynvim`/`Neovim::Ext` required.
