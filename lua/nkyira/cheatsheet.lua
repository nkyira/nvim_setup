local M = {}

local win = nil

local function close()
  if win and vim.api.nvim_win_is_valid(win) then
    vim.api.nvim_win_close(win, true)
  end
  win = nil
end

local function leader_key()
  local leader = vim.g.mapleader
  if type(leader) ~= "string" or leader == "" then
    leader = "\\"
  end
  return vim.api.nvim_replace_termcodes(leader, true, false, true)
end

local function lhs_display(lhs)
  local leader = leader_key()
  if leader ~= "" and lhs:sub(1, #leader) == leader then
    lhs = "<leader>" .. lhs:sub(#leader + 1)
  end
  return (lhs:gsub("<M%-", "<A-"))
end

local function expand_lhs(lhs)
  if lhs:sub(1, 8) == "<leader>" then
    lhs = leader_key() .. lhs:sub(9)
  end
  return vim.api.nvim_replace_termcodes(lhs, true, false, true)
end

local function rhs_display(m)
  if m.desc and m.desc ~= "" then
    return m.desc
  end

  local rhs = m.rhs or ""
  rhs = rhs:gsub("^<Cmd>", ""):gsub("<[Cc][Rr]>$", "")
  rhs = rhs:gsub("^:", ""):gsub("<[Cc][Rr]>$", "")
  if rhs == "" then
    return "(function)"
  end
  return rhs
end

local function is_user_map(m)
  local lhs = m.lhs or ""
  local leader = leader_key()
  return lhs:sub(1, #leader) == leader
    or lhs == "<Tab>"
    or lhs == "<M-j>"
    or lhs == "<M-k>"
    or lhs == "<A-j>"
    or lhs == "<A-k>"
end

local function add(entries, seen, m, mode, source)
  local lhs = m.lhs or ""
  if lhs == "" or lhs:find("<Plug>", 1, true) then
    return
  end
  local key = mode .. "\0" .. lhs
  if seen[key] then
    return
  end
  seen[key] = true
  entries[#entries + 1] = {
    mode = mode,
    lhs = lhs,
    desc = rhs_display(m),
    source = source,
  }
end

local function collect()
  local entries = {}
  local seen = {}

  for _, mode in ipairs({ "n", "x", "t" }) do
    for _, m in ipairs(vim.api.nvim_buf_get_keymap(0, mode)) do
      if m.desc and m.desc ~= "" then
        add(entries, seen, m, mode, "buffer")
      end
    end
  end

  for _, m in ipairs(require("nkyira.lsp").maps) do
    add(entries, seen, { lhs = expand_lhs(m.lhs), desc = m.desc }, m.mode, "buffer")
  end

  for _, mode in ipairs({ "n", "x", "t" }) do
    for _, m in ipairs(vim.api.nvim_get_keymap(mode)) do
      if is_user_map(m) then
        add(entries, seen, m, mode, "global")
      end
    end
  end

  return entries
end

local function section(entry)
  if entry.source == "buffer" then
    return 4, "LSP / Buffer"
  end
  if entry.mode == "n" then
    return 1, "Normal"
  end
  if entry.mode == "x" then
    return 2, "Visual"
  end
  return 3, "Terminal"
end

local function build_lines()
  local entries = collect()
  table.sort(entries, function(a, b)
    local sa = section(a)
    local sb = section(b)
    if sa ~= sb then
      return sa < sb
    end
    return lhs_display(a.lhs) < lhs_display(b.lhs)
  end)

  local lines = {}
  local current
  for _, entry in ipairs(entries) do
    local _, title = section(entry)
    if current ~= title then
      if #lines > 0 then
        lines[#lines + 1] = ""
      end
      lines[#lines + 1] = title
      current = title
    end
    lines[#lines + 1] = string.format("  %-26s %s", lhs_display(entry.lhs), entry.desc)
  end

  if #lines == 0 then
    lines[1] = "No keymaps found"
  end

  return lines
end

function M.toggle()
  if win and vim.api.nvim_win_is_valid(win) then
    close()
    return
  end

  local lines = build_lines()
  local width = math.max(50, math.floor(vim.o.columns * 0.85))
  local height = math.max(10, math.min(#lines, math.floor(vim.o.lines * 0.8)))
  local row = math.floor((vim.o.lines - height) / 2)
  local col = math.floor((vim.o.columns - width) / 2)

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].swapfile = false

  vim.keymap.set("n", "<Esc>", close, {
    buffer = buf,
    silent = true,
    desc = "Close cheatsheet",
  })

  win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    row = row,
    col = col,
    style = "minimal",
    border = "rounded",
    title = " Keymaps ",
    title_pos = "center",
  })
end

local augroup = vim.api.nvim_create_augroup("NkyiraCheatsheet", { clear = true })
vim.api.nvim_create_autocmd("WinClosed", {
  group = augroup,
  callback = function(args)
    if win and tonumber(args.match) == win then
      win = nil
    end
  end,
})

return M
