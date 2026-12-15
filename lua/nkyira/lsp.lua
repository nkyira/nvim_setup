local M = {}

M.maps = {
  { mode = "n", lhs = "gd", rhs = function() vim.lsp.buf.definition() end, desc = "Go to definition" },
  { mode = "n", lhs = "gr", rhs = function() vim.lsp.buf.references() end, desc = "References" },
  { mode = "n", lhs = "gI", rhs = function() vim.lsp.buf.implementation() end, desc = "Go to implementation" },
  { mode = "n", lhs = "K", rhs = function() vim.lsp.buf.hover() end, desc = "Hover" },
  { mode = "n", lhs = "<leader>rn", rhs = function() vim.lsp.buf.rename() end, desc = "Rename symbol" },
  { mode = "n", lhs = "<leader>ca", rhs = function() vim.lsp.buf.code_action() end, desc = "Code action" },
  { mode = "n", lhs = "<leader>lf", rhs = function() vim.lsp.buf.format({ async = true }) end, desc = "Format buffer" },
  { mode = "n", lhs = "<leader>d", rhs = function() vim.diagnostic.open_float() end, desc = "Line diagnostics" },
  { mode = "n", lhs = "[d", rhs = function() vim.diagnostic.jump({ count = -1 }) end, desc = "Previous diagnostic" },
  { mode = "n", lhs = "]d", rhs = function() vim.diagnostic.jump({ count = 1 }) end, desc = "Next diagnostic" },
}

function M.map_buffer(buf)
  for _, m in ipairs(M.maps) do
    vim.keymap.set(m.mode, m.lhs, m.rhs, { buffer = buf, desc = m.desc })
  end
end

return M
