-- lua/yourname/keymaps.lua
local map = vim.keymap.set

local function rg_map(lhs, cmd, desc)
  if vim.fn.executable("rg") == 1 then
    map("n", lhs, "<cmd>" .. cmd .. "<cr>", { noremap = true, silent = true, desc = desc })
  else
    map("n", lhs, function()
      vim.notify("ripgrep (rg) is not installed", vim.log.levels.WARN)
    end, { noremap = true, silent = true, desc = desc })
  end
end

map("n", "<leader>w", ":w<CR>", { noremap = true, silent = true, desc = "Save" })
map("n", "<leader>q", ":q<CR>", { noremap = true, silent = true, desc = "Quit" })
map("n", "<leader>Q", ":q!<CR>", { noremap = true, silent = true, desc = "Force quit" })

map("n", "<A-j>", ":m .+1<CR>==", { noremap = true, silent = true, desc = "Move line down" })
map("n", "<A-k>", ":m .-2<CR>==", { noremap = true, silent = true, desc = "Move line up" })
map("x", "<A-j>", ":m '>+1<CR>gv=gv", { noremap = true, silent = true, desc = "Move selection down" })
map("x", "<A-k>", ":m '<-2<CR>gv=gv", { noremap = true, silent = true, desc = "Move selection up" })

map("n", "<leader><Tab>", ":bn<CR>", { noremap = true, silent = true, desc = "Next buffer" })
map("n", "<leader><S-Tab>", ":bp<CR>", { noremap = true, silent = true, desc = "Previous buffer" })

map("n", "<Tab>", "<C-W>w", { noremap = true, silent = true, desc = "Next window" })

map("n", "<leader>v", ":vsplit<CR>", { noremap = true, silent = true, desc = "Vertical split" })
map("n", "<leader>s", ":split<CR>", { noremap = true, silent = true, desc = "Horizontal split" })

map("n", "<leader>cp", function()
  local path = vim.fn.expand("%:p")
  if path == "" then
    vim.notify("Buffer has no file path", vim.log.levels.WARN)
    return
  end
  vim.fn.setreg('"', path)
  if vim.fn.has("clipboard") == 1 then
    vim.fn.setreg("+", path)
  end
  vim.notify("Copied: " .. path)
end, { noremap = true, silent = true, desc = "Copy file path" })

map("n", "<leader>cd", function()
  local dir = vim.fn.expand("%:p:h")
  if dir == "" then
    vim.notify("Buffer has no file path", vim.log.levels.WARN)
    return
  end
  vim.cmd("cd " .. vim.fn.fnameescape(dir))
  vim.notify("cwd: " .. vim.fn.getcwd())
end, { noremap = true, silent = true, desc = "Change directory to file" })

map("n", "-", "<cmd>Oil<cr>", { noremap = true, silent = true, desc = "Open file explorer (Oil)" })

local compile = require("nkyira.compile")
map("n", "<leader>cb", compile.generate_compile_db, { noremap = true, silent = true, desc = "Generate compile_commands.json" })

local terminal = require("nkyira.terminal")
map("n", "<leader>t", terminal.toggle, { noremap = true, silent = true, desc = "Toggle floating terminal" })

map("n", "<leader>ff", "<cmd>Telescope find_files<cr>", { noremap = true, silent = true, desc = "Find files" })
rg_map("<leader>fg", "Telescope live_grep", "Live grep")
map("n", "<leader>fb", "<cmd>Telescope buffers<cr>", { noremap = true, silent = true, desc = "Buffers" })
map("n", "<leader>fh", "<cmd>Telescope help_tags<cr>", { noremap = true, silent = true, desc = "Help tags" })
rg_map("<leader>fw", "Telescope grep_string", "Grep word under cursor")
map("n", "<leader>fs", "<cmd>Telescope lsp_document_symbols<cr>", { noremap = true, silent = true, desc = "Document symbols" })
map("n", "<leader>fk", "<cmd>Telescope keymaps<cr>", { noremap = true, silent = true, desc = "Keymaps (Telescope)" })

map("n", "<leader>mp", "<cmd>MarkdownPreviewToggle<cr>", { noremap = true, silent = true, desc = "Toggle Markdown preview" })

local comments = require("nkyira.comments")
map("x", "<leader>7", comments.comment_visual, { noremap = true, silent = true, desc = "Comment selection" })
map("n", "<leader>7", comments.toggle_normal, { noremap = true, silent = true, desc = "Toggle comment" })

local cheatsheet = require("nkyira.cheatsheet")
map("n", "<leader>k", cheatsheet.toggle, { noremap = true, silent = true, desc = "Keymap cheatsheet" })

require("nkyira.git")

map("n", "<leader>uh", ":noh<CR>", { noremap = true, silent = true, desc = "Clear search highlights" })
map("n", "<leader>uw", function()
  vim.wo.wrap = not vim.wo.wrap
end, { noremap = true, silent = true, desc = "Toggle wrap" })
map("n", "<leader>us", function()
  vim.wo.spell = not vim.wo.spell
end, { noremap = true, silent = true, desc = "Toggle spell" })
map("n", "<leader>un", function()
  local enable = not (vim.wo.number and vim.wo.relativenumber)
  vim.wo.number = enable
  vim.wo.relativenumber = enable
end, { noremap = true, silent = true, desc = "Toggle line numbers" })

map("n", "<leader>h", vim.diagnostic.open_float, { noremap = true, silent = true, desc = "Line diagnostics" })

-- map("n", "<leader>h", ":Stdheader<cr>", opts)
-- map("n", "<leader>1", function()
--   vim.cmd("Stdheader") -- inserts the header
--   vim.cmd("$r ~/.config/nvim/templates/ClassTemplate.hpp")  -- appends template at the end
-- end, opts)
