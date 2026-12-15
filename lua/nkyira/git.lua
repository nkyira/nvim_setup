local map = vim.keymap.set

-- hunk navigation
map("n", "]c", function() require("gitsigns").next_hunk() end, { noremap = true, silent = true, desc = "Next git hunk" })
map("n", "[c", function() require("gitsigns").prev_hunk() end, { noremap = true, silent = true, desc = "Previous git hunk" })

-- gitsigns hunk actions
map("n", "<leader>gs", function() require("gitsigns").stage_hunk() end, { noremap = true, silent = true, desc = "Stage hunk" })
map("n", "<leader>gr", function() require("gitsigns").reset_hunk() end, { noremap = true, silent = true, desc = "Reset hunk" })
map("n", "<leader>gp", function() require("gitsigns").preview_hunk() end, { noremap = true, silent = true, desc = "Preview hunk" })
map("n", "<leader>gb", function() require("gitsigns").toggle_current_line_blame() end, { noremap = true, silent = true, desc = "Toggle line blame" })
map("n", "<leader>gD", function() require("gitsigns").diffthis() end, { noremap = true, silent = true, desc = "Diff this buffer" })

-- diffview
map("n", "<leader>gv", "<cmd>DiffviewOpen<cr>", { noremap = true, silent = true, desc = "Open diff view" })
map("n", "<leader>gV", "<cmd>DiffviewClose<cr>", { noremap = true, silent = true, desc = "Close diff view" })
map("n", "<leader>gh", "<cmd>DiffviewFileHistory %<cr>", { noremap = true, silent = true, desc = "File history" })
map("n", "<leader>gH", "<cmd>DiffviewFileHistory<cr>", { noremap = true, silent = true, desc = "Repo history" })

-- telescope git pickers (builtin)
map("n", "<leader>gf", "<cmd>Telescope git_files<cr>", { noremap = true, silent = true, desc = "Git files" })
map("n", "<leader>gc", "<cmd>Telescope git_commits<cr>", { noremap = true, silent = true, desc = "Git commits" })
map("n", "<leader>gB", "<cmd>Telescope git_branches<cr>", { noremap = true, silent = true, desc = "Git branches" })
map("n", "<leader>gt", "<cmd>Telescope git_status<cr>", { noremap = true, silent = true, desc = "Git status" })

-- close git diff/preview buffers with <Esc>
local esc_group = vim.api.nvim_create_augroup("NkyiraGitEsc", { clear = true })

local function in_diffview()
  local ok, lib = pcall(require, "diffview.lib")
  if not ok then
    return false
  end
  local fn = lib.get_current_view
  if type(fn) ~= "function" then
    return false
  end
  local got, view = pcall(fn)
  return got and view ~= nil
end

local function map_esc(buf, rhs, desc)
  vim.keymap.set("n", "<Esc>", rhs, { buffer = buf, silent = true, desc = desc })
end

vim.api.nvim_create_autocmd({ "BufEnter", "WinEnter" }, {
  group = esc_group,
  callback = function()
    local buf = vim.api.nvim_get_current_buf()
    if vim.api.nvim_win_get_config(0).relative ~= "" and vim.bo[buf].filetype == "diff" then
      map_esc(buf, function()
        vim.api.nvim_win_close(0, true)
      end, "Close diff preview")
    elseif in_diffview() then
      map_esc(buf, "<cmd>DiffviewClose<cr>", "Close diffview")
    elseif vim.wo.diff then
      map_esc(buf, function()
        if not pcall(vim.cmd, "tabclose") then
          vim.cmd("close")
        end
      end, "Close git diff")
    end
  end,
})
