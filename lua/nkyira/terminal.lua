local M = {}

local source = debug.getinfo(1, "S").source
if source:sub(1, 1) == "@" then
  source = source:sub(2)
end
local bin_dir = vim.fn.fnamemodify(source, ":h:h:h") .. "/bin"

local float_win = nil
local float_buf = nil
local main_win = nil

local actions = {
  edit = "edit",
  split = "split",
  vsplit = "vsplit",
}

local function is_float(win)
  return vim.api.nvim_win_get_config(win).relative ~= ""
end

local function pick_main_win()
  local current = vim.api.nvim_get_current_win()
  if not is_float(current) then
    return current
  end

  local previous = vim.fn.win_getid(vim.fn.winnr("#"))
  if previous ~= 0 and not is_float(previous) then
    return previous
  end

  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if not is_float(win) then
      return win
    end
  end

  return current
end

local function server_address()
  local address = vim.v.servername
  if address == nil or address == "" then
    address = vim.fn.serverstart()
  end
  return address
end

local function float_geometry()
  local width = math.max(20, math.floor(vim.o.columns * 0.8))
  local height = math.max(5, math.floor(vim.o.lines * 0.8))
  local row = math.floor((vim.o.lines - height) / 2)
  local col = math.floor((vim.o.columns - width) / 2)
  return width, height, row, col
end

local function close()
  if float_win and vim.api.nvim_win_is_valid(float_win) then
    vim.api.nvim_win_close(float_win, true)
  end
  float_win = nil
end

local function reset_terminal(buf)
  local win = float_win
  if win and vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_buf(win) == buf then
    float_win = nil
    pcall(vim.api.nvim_win_close, win, true)
  end

  if float_buf == buf then
    float_buf = nil
  end

  if vim.api.nvim_buf_is_valid(buf) then
    pcall(vim.api.nvim_buf_delete, buf, { force = true })
  end
end

function M.open_base64(encoded, action)
  local ok, payload = pcall(vim.base64.decode, encoded)
  if not ok or not payload or payload == "" then
    return
  end

  local target = main_win
  if not (target and vim.api.nvim_win_is_valid(target)) or is_float(target) then
    target = nil
    for _, win in ipairs(vim.api.nvim_list_wins()) do
      if not is_float(win) then
        target = win
        break
      end
    end
  end

  if not target then
    vim.notify("No window available to open file", vim.log.levels.WARN)
    return
  end

  local command = actions[action] or actions.edit

  for entry in payload:gmatch("[^\n]+") do
    local path, line = entry:match("^(.-):(%d+)$")
    if not path or path == "" then
      path = entry
      line = nil
    end

    local cmd = command .. " " .. vim.fn.fnameescape(path)
    local number = tonumber(line)
    if number and number > 0 then
      cmd = cmd .. " | normal! " .. number .. "Gzz"
    end

    vim.fn.win_execute(target, cmd)
  end
end

function M.toggle()
  if float_win and vim.api.nvim_win_is_valid(float_win) then
    close()
    return
  end

  main_win = pick_main_win()

  local width, height, row, col = float_geometry()

  if not (float_buf and vim.api.nvim_buf_is_valid(float_buf)) then
    float_buf = vim.api.nvim_create_buf(false, false)
  end
  local buf = float_buf

  vim.keymap.set("t", "<Esc>", "<C-\\><C-n>", {
    buffer = buf,
    silent = true,
    desc = "Exit terminal insert mode",
  })
  vim.keymap.set("n", "<Esc>", close, {
    buffer = buf,
    silent = true,
    desc = "Close floating terminal",
  })

  float_win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    row = row,
    col = col,
    style = "minimal",
    border = "rounded",
  })

  if vim.bo[buf].buftype ~= "terminal" then
    local env = vim.fn.environ()
    env.PATH = bin_dir .. (env.PATH and (":" .. env.PATH) or "")
    env.NVIM = server_address()
    vim.fn.termopen(vim.o.shell, {
      env = env,
      on_exit = function()
        vim.schedule(function()
          reset_terminal(buf)
        end)
      end,
    })
    vim.bo[buf].bufhidden = "hide"
  end

  vim.cmd("startinsert")
end

local augroup = vim.api.nvim_create_augroup("NkyiraTerminal", { clear = true })
vim.api.nvim_create_autocmd("WinClosed", {
  group = augroup,
  callback = function(args)
    if float_win and tonumber(args.match) == float_win then
      float_win = nil
    end
  end,
})
vim.api.nvim_create_autocmd("VimResized", {
  group = augroup,
  callback = function()
    if not (float_win and vim.api.nvim_win_is_valid(float_win)) then
      return
    end

    local width, height, row, col = float_geometry()
    pcall(vim.api.nvim_win_set_config, float_win, {
      relative = "editor",
      width = width,
      height = height,
      row = row,
      col = col,
    })
  end,
})

return M
