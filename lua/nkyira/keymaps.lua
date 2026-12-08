-- lua/yourname/keymaps.lua
local map = vim.keymap.set
local opts = { noremap = true, silent = true }

map("n", "<leader>w", ":w<CR>", opts)
map("n", "<leader>q", ":q<CR>", opts)
map("n", "<leader>Q", ":q!<CR>", opts)
map("n", "<leader>c", ":noh<CR>", opts)

map("n", "<leader><Tab>", ":bn<CR>", opts)
map("n", "<leader><S-Tab>", ":bp<CR>", opts)

map("n", "<Tab>", "<C-W>w", opts)

map("n", "<leader>v", ":vsplit<CR>", opts)
map("n", "<leader>s", ":split<CR>", opts)

local term_buf = nil

local function open_terminal(vertical)
  if term_buf and vim.api.nvim_buf_is_valid(term_buf) then
    for _, win in ipairs(vim.api.nvim_list_wins()) do
      if vim.api.nvim_win_get_buf(win) == term_buf then
        return
      end
    end
    vim.cmd(vertical and "vsplit" or "split")
    vim.api.nvim_win_set_buf(0, term_buf)
  else
    vim.cmd(vertical and "vsplit" or "split")
    vim.cmd("terminal")
    term_buf = vim.api.nvim_get_current_buf()
    vim.bo[term_buf].bufhidden = "hide"
  end
end

map("n", "<leader>tv", function()
  open_terminal(true)
end, opts)
map("n", "<leader>ts", function()
  open_terminal(false)
end, opts)

map("n", "<leader>ff", "<cmd>Telescope find_files<cr>", opts)
map("n", "<leader>fg", "<cmd>Telescope live_grep<cr>", opts)
map("n", "<leader>fb", "<cmd>Telescope buffers<cr>", opts)
map("n", "<leader>fh", "<cmd>Telescope help_tags<cr>", opts)

map("n", "<leader>mp", "<cmd>MarkdownPreviewToggle<cr>", opts)

map("n", "<leader>e", ":NvimTreeToggle<cr>", opts)


map("n", "<leader>h", vim.diagnostic.open_float, opts)

-- map("n", "<leader>h", ":Stdheader<cr>", opts)
-- map("n", "<leader>1", function()
--   vim.cmd("Stdheader") -- inserts the header
--   vim.cmd("$r ~/.config/nvim/templates/ClassTemplate.hpp")  -- appends template at the end
-- end, opts)
