local M = {}

local makefiles = { "Makefile", "makefile", "GNUmakefile" }

local function project_root()
  local name = vim.api.nvim_buf_get_name(0)
  local start = name ~= "" and name or vim.fn.getcwd()
  return vim.fs.root(start, makefiles) or vim.fs.root(start, { ".git" }) or vim.fn.getcwd()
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
      if not pcall(vim.cmd, "LspRestart clangd") then
        vim.notify("Restart clangd manually: :LspRestart clangd", vim.log.levels.WARN)
      end
    else
      local msg = (result.stderr ~= "" and result.stderr) or result.stdout or ""
      vim.notify("compile_commands.json generation failed:\n" .. msg, vim.log.levels.ERROR)
    end
  end))
end

return M
