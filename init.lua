-- ===========================================================================
-- 1. Bootstrap lazy.nvim (clone it into the data dir on first run)
-- ===========================================================================
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

-- ===========================================================================
-- 2. Leader keys and global options (set before lazy loads mappings)
-- ===========================================================================
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"
vim.opt.clipboard = "unnamedplus"
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- Prefer user-local tools (pip --user, npm user prefix, manual binaries)
for _, dir in ipairs({ "~/.local/bin", "~/.cargo/bin" }) do
  dir = vim.fn.expand(dir)
  if vim.fn.isdirectory(dir) == 1 and not (vim.env.PATH or ""):find(dir, 1, true) then
    vim.env.PATH = dir .. ":" .. (vim.env.PATH or "")
  end
end

-- ===========================================================================
-- 3. Plugins managed by lazy.nvim
-- ===========================================================================
require("lazy").setup({
  { "nvim-treesitter/nvim-treesitter" },
  { "neovim/nvim-lspconfig" },
  { "nvim-telescope/telescope.nvim" },
  {
    "lewis6991/gitsigns.nvim",
    config = function()
      require("gitsigns").setup({})
    end,
  },
  {
    "sindrets/diffview.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory" },
  },
  {
    "stevearc/oil.nvim",
    lazy = false,
    config = function()
      require("oil").setup({
        default_file_explorer = true,
        view_options = {
          show_hidden = true,
        },
        columns = { "icon", "permissions", "size", "mtime" },
      })
    end,
  },
  {
    "iamcco/markdown-preview.nvim",
    cmd = { "MarkdownPreview", "MarkdownPreviewToggle", "MarkdownPreviewStop" },
    ft = { "markdown" },
    build = function()
      vim.opt.runtimepath:append(vim.fn.getcwd())
      vim.fn["mkdp#util#install"]()
    end,
    config = function()
      vim.g.mkdp_auto_close = 1
      vim.g.mkdp_refresh_slow = 0
      vim.g.mkdp_echo_preview_url = 1
    end,
  },
  { "hrsh7th/nvim-cmp" },
  { "hrsh7th/cmp-nvim-lsp" },
  { "hrsh7th/cmp-buffer" },
  { "hrsh7th/cmp-path" },
  { "folke/tokyonight.nvim" },
}, {
  rocks = { enabled = false },
})

-- ===========================================================================
-- 4. Native LSP: capabilities, per-server settings, enabled servers
-- ===========================================================================
local capabilities = require("cmp_nvim_lsp").default_capabilities()
capabilities.textDocument.semanticTokens = nil

vim.lsp.config("*", { capabilities = capabilities })

vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      runtime = { version = "LuaJIT" },
      workspace = {
        library = vim.api.nvim_get_runtime_file("", true),
        checkThirdParty = false,
      },
    },
  },
})

vim.lsp.config("clangd", {
  filetypes = { "c", "cpp", "objc", "objcpp", "cuda" },
  cmd = { "clangd", "--background-index", "--query-driver=/usr/bin/*,/usr/local/bin/*" },
})

-- Enable only servers whose binary is available on PATH
local function has_bin(bin)
  return vim.fn.executable(bin) == 1
end

local servers = {}
if has_bin("clangd") then
  servers[#servers + 1] = "clangd"
end
if has_bin("rust-analyzer") then
  servers[#servers + 1] = "rust_analyzer"
end
if has_bin("typescript-language-server") then
  servers[#servers + 1] = "ts_ls"
end
if has_bin("lua-language-server") then
  servers[#servers + 1] = "lua_ls"
end

if has_bin("pyright-langserver") then
  servers[#servers + 1] = "pyright"
elseif has_bin("basedpyright-langserver") then
  servers[#servers + 1] = "basedpyright"
elseif has_bin("ruff") then
  servers[#servers + 1] = "ruff"
elseif has_bin("pylsp") then
  servers[#servers + 1] = "pylsp"
end

vim.lsp.enable(servers)

-- ===========================================================================
-- 5. Diagnostics display
-- ===========================================================================
vim.diagnostic.config({
  virtual_text = true,
  signs = true,
  underline = true,
  update_in_insert = false,
  severity_sort = true,
})

-- ===========================================================================
-- 6. Buffer-local LSP keymaps (only for buffers with an active server)
-- ===========================================================================
local lsp_maps = require("nkyira.lsp")

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    lsp_maps.map_buffer(args.buf)
  end,
})

-- ===========================================================================
-- 7. Colorscheme
-- ===========================================================================
vim.cmd.colorscheme("tokyonight-night")

-- ===========================================================================
-- 8. Completion (nvim-cmp): insert-mode mappings and sources
-- ===========================================================================
local cmp = require("cmp")
cmp.setup({
  mapping = cmp.mapping.preset.insert({
    ["<Tab>"] = cmp.mapping.select_next_item(),
    ["<S-Tab>"] = cmp.mapping.select_prev_item(),
    ["<CR>"] = cmp.mapping.confirm({ select = true }),
  }),
  sources = {
    { name = "nvim_lsp" },
    { name = "buffer" },
    { name = "path" },
  },
})

-- ===========================================================================
-- 9. Local modules (settings last so its highlight overrides win)
-- ===========================================================================
require("nkyira.keymaps")
require("nkyira.settings")
