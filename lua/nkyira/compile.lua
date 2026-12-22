local M = {}

local makefiles = { "Makefile", "makefile", "GNUmakefile" }

local function project_root()
  local name = vim.api.nvim_buf_get_name(0)
  local start = name ~= "" and name or vim.fn.getcwd()
  return vim.fs.root(start, makefiles) or vim.fs.root(start, { ".git" }) or vim.fn.getcwd()
end

local function restart_clangd()
  local clients = vim.lsp.get_clients({ name = "clangd" })
  if #clients == 0 then
    return
  end

  local bufs = {}
  local seen = {}
  for _, client in ipairs(clients) do
    for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
      if
        vim.api.nvim_buf_is_valid(bufnr)
        and vim.lsp.buf_is_attached(bufnr, client.id)
        and not seen[bufnr]
      then
        seen[bufnr] = true
        bufs[#bufs + 1] = bufnr
      end
    end
  end

  for _, client in ipairs(clients) do
    client:stop(true)
  end

  vim.wait(1000, function()
    return #vim.lsp.get_clients({ name = "clangd" }) == 0
  end, 25)

  for _, bufnr in ipairs(bufs) do
    if vim.api.nvim_buf_is_valid(bufnr) then
      vim.api.nvim_exec_autocmds("FileType", { group = "nvim.lsp.enable", buffer = bufnr })
    end
  end
end

function M.generate_compile_db()
  local root = project_root()
  local cmd
  if vim.fn.executable("bear") == 1 then
    cmd = { "bear", "--", "make" }
  elseif vim.fn.executable("compiledb") == 1 then
    cmd = { "compiledb", "make" }
  else
    vim.notify("Install bear or compiledb (pip install --user compiledb)", vim.log.levels.WARN)
    return
  end

  vim.notify("Generating compile_commands.json in " .. root .. " ...")
  vim.system(cmd, { cwd = root, text = true }, vim.schedule_wrap(function(result)
    if result.code == 0 then
      vim.notify("compile_commands.json updated; restarting clangd", vim.log.levels.INFO)
      restart_clangd()
    else
      local msg = (result.stderr ~= "" and result.stderr) or result.stdout or ""
      vim.notify("compile_commands.json generation failed:\n" .. msg, vim.log.levels.ERROR)
    end
  end))
end

return M
