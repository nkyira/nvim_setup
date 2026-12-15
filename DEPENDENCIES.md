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

Enabled in `init.lua` (`vim.lsp.enable`), installed separately (no Mason):

| Server | Language | Install (example) |
| --- | --- | --- |
| `clangd` | C/C++ | system package manager |
| `rust-analyzer` | Rust | `rustup component add rust-analyzer` |
| `typescript-language-server` (`ts_ls`) | TS/JS | `npm i -g typescript typescript-language-server` |
| `lua-language-server` (`lua_ls`) | Lua | system package manager / release binary |
| `pyright` (`pyright-langserver`) | Python | `npm i -g pyright` |

## Notes

- LuaRocks support is disabled (`rocks = { enabled = false }`), so no `luarocks`/`hererocks` is needed.
- Node/Perl/Ruby/Python providers are disabled in `settings.lua`; no `pynvim`/`Neovim::Ext` required.
