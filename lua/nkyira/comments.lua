local M = {}

local function notify(msg, level)
  vim.notify(msg, level or vim.log.levels.INFO, { title = "Comment" })
end

local function split_commentstring()
  local cs = vim.bo.commentstring
  if not cs or cs == "" then
    return nil
  end
  local left, right = cs:match("^(.-)%%s(.*)$")
  if not left then
    return nil
  end
  return left, right
end

local function split_entries(comments)
  local entries = {}
  local current = {}
  local i = 1
  while i <= #comments do
    local char = comments:sub(i, i)
    if char == "\\" and i < #comments then
      current[#current + 1] = comments:sub(i, i + 1)
      i = i + 2
    elseif char == "," then
      entries[#entries + 1] = table.concat(current)
      current = {}
      i = i + 1
    else
      current[#current + 1] = char
      i = i + 1
    end
  end
  entries[#entries + 1] = table.concat(current)
  return entries
end

local function block_from_comments(comments)
  if not comments or comments == "" then
    return nil
  end

  local groups = {}
  local current
  for _, entry in ipairs(split_entries(comments)) do
    local flags, text = entry:match("^([^:]*):(.*)$")
    if flags and text then
      local kind = flags:sub(1, 1)
      if kind == "s" then
        current = { flags = flags, open = text }
        groups[#groups + 1] = current
      elseif kind == "e" and current then
        current.close = text
        current = nil
      end
    end
  end

  local best
  for _, group in ipairs(groups) do
    if group.open and group.close then
      local level = tonumber(group.flags:match("%d")) or 1
      local offset = group.flags:find("O", 1, true) ~= nil
      if not offset and level >= 1 then
        local score = level == 1 and 2 or 1
        if not best or score > best.score then
          best = { open = group.open, close = group.close, score = score }
        end
      end
    end
  end

  return best and { open = best.open, close = best.close } or nil
end

local function resolve()
  local left, right = split_commentstring()
  local block
  local line

  if left then
    if right and right ~= "" then
      block = { open = left, close = right }
    else
      line = left
    end
  end

  if not block then
    block = block_from_comments(vim.bo.comments)
  end

  if not block and not line then
    return nil
  end

  return { block = block, line = line }
end

local function get_line(buf, row)
  return vim.api.nvim_buf_get_lines(buf, row - 1, row, false)[1] or ""
end

local function set_line(buf, row, text)
  vim.api.nvim_buf_set_lines(buf, row - 1, row, false, { text })
end

local function is_line_comment(line, token)
  if not token or token == "" then
    return false
  end
  local rest = line:match("^%s*(.*)$") or ""
  return rest:sub(1, #token) == token
end

local function is_extended_opener(line, e, open)
  if open:sub(-1) ~= "*" then
    return false
  end
  local next_char = line:sub(e + 1, e + 1)
  return next_char == "!" or next_char == "*"
end

local function find_last(line, token, max_start)
  if token == "" then
    return nil
  end
  local found
  local init = 1
  while true do
    local s, e = line:find(token, init, true)
    if not s or s > max_start then
      break
    end
    found = { s, e }
    init = s + 1
  end
  return found
end

local function find_first(line, token, min_start)
  if token == "" then
    return nil
  end
  local init = 1
  while true do
    local s, e = line:find(token, init, true)
    if not s then
      return nil
    end
    if s >= min_start then
      return { s, e }
    end
    init = s + 1
  end
end

local function remove_inline(line, open_s, open_e, close_s, close_e)
  local mid_start = open_e + 1
  local mid_end = close_s - 1
  if line:sub(mid_start, mid_start) == " " then
    mid_start = mid_start + 1
  end
  if mid_end >= mid_start and line:sub(mid_end, mid_end) == " " then
    mid_end = mid_end - 1
  end
  return line:sub(1, open_s - 1) .. line:sub(mid_start, mid_end) .. line:sub(close_e + 1)
end

local function remove_open_token(line, s, e)
  local rest = line:sub(e + 1)
  if rest:sub(1, 1) == " " then
    rest = rest:sub(2)
  end
  return line:sub(1, s - 1) .. rest
end

local function remove_close_token(line, s, e)
  local pre = line:sub(1, s - 1)
  if pre:sub(-1) == " " then
    pre = pre:sub(1, -2)
  end
  return pre .. line:sub(e + 1)
end

local function comment_range(buf, sl, el, cfg)
  if cfg.block then
    local open = vim.trim(cfg.block.open)
    local close = vim.trim(cfg.block.close)
    local first = get_line(buf, sl)
    local last = get_line(buf, el)
    local first_trim = vim.trim(first)
    local last_trim = vim.trim(last)

    if first_trim:sub(1, #open) == open and last_trim:sub(-#close) == close then
      notify("Already commented")
      return
    end

    if sl == el then
      local indent, rest = first:match("^(%s*)(.*)$")
      set_line(buf, sl, indent .. cfg.block.open .. rest .. cfg.block.close)
    else
      local indent = first:match("^%s*") or ""
      vim.api.nvim_buf_set_lines(buf, el, el, false, { indent .. close })
      vim.api.nvim_buf_set_lines(buf, sl - 1, sl - 1, false, { indent .. open })
    end
    return
  end

  local token = vim.trim(cfg.line)
  local changed = false
  for row = sl, el do
    local line = get_line(buf, row)
    if vim.trim(line) ~= "" and not is_line_comment(line, token) then
      local indent, rest = line:match("^(%s*)(.*)$")
      set_line(buf, row, indent .. cfg.line .. rest)
      changed = true
    end
  end
  if not changed then
    notify("Already commented")
  end
end

function M.comment_visual()
  local buf = vim.api.nvim_get_current_buf()
  if not vim.bo[buf].modifiable then
    notify("Buffer is not modifiable", vim.log.levels.WARN)
    return
  end

  local cfg = resolve()
  if not cfg then
    notify("No comment syntax for this filetype", vim.log.levels.WARN)
    return
  end

  local sl = vim.fn.getpos("v")[2]
  local el = vim.fn.getpos(".")[2]
  if sl > el then
    sl, el = el, sl
  end

  vim.api.nvim_feedkeys(
    vim.api.nvim_replace_termcodes("<Esc>", true, false, true),
    "nx",
    false
  )

  comment_range(buf, sl, el, cfg)
end

local function toggle_line(buf, row, prefix)
  local line = get_line(buf, row)
  local token = vim.trim(prefix)
  local indent, rest = line:match("^(%s*)(.*)$")

  if is_line_comment(line, token) then
    rest = rest:sub(#token + 1)
    if rest:sub(1, 1) == " " then
      rest = rest:sub(2)
    end
    set_line(buf, row, indent .. rest)
  else
    set_line(buf, row, indent .. prefix .. rest)
  end
end

local function find_opener_above(buf, row, open, close, line_token)
  local first = math.max(1, row - 200)
  local lines = vim.api.nvim_buf_get_lines(buf, first - 1, row - 1, false)
  for i = #lines, 1, -1 do
    local line = lines[i]
    if is_line_comment(line, line_token) or line:find(close, 1, true) then
      return nil
    end
    local found = find_last(line, open, #line)
    if found then
      return first + i - 1, found[1], found[2], is_extended_opener(line, found[2], open)
    end
  end
  return nil
end

local function find_closer_below(buf, row, open, close, line_token)
  local last = math.min(vim.api.nvim_buf_line_count(buf), row + 200)
  local lines = vim.api.nvim_buf_get_lines(buf, row, last, false)
  for i = 1, #lines do
    local line = lines[i]
    if is_line_comment(line, line_token) or line:find(open, 1, true) then
      return nil
    end
    local found = find_first(line, close, 1)
    if found then
      return row + i, found[1], found[2]
    end
  end
  return nil
end

local function apply_multiline(buf, open_row, open_s, open_e, close_row, close_s, close_e)
  local new_open = remove_open_token(get_line(buf, open_row), open_s, open_e)
  local new_close = remove_close_token(get_line(buf, close_row), close_s, close_e)

  if vim.trim(new_close) == "" then
    vim.api.nvim_buf_set_lines(buf, close_row - 1, close_row, false, {})
  else
    set_line(buf, close_row, new_close)
  end

  if vim.trim(new_open) == "" then
    vim.api.nvim_buf_set_lines(buf, open_row - 1, open_row, false, {})
  else
    set_line(buf, open_row, new_open)
  end
end

local function uncomment_block(buf, row, col, open, close, line_token)
  local line = get_line(buf, row)
  local opener = find_last(line, open, col)

  if not opener then
    local indent, rest = line:match("^(%s*)(.*)$")
    if rest:sub(1, #open) == open then
      opener = { #indent + 1, #indent + #open }
    end
  end

  if opener then
    if is_extended_opener(line, opener[2], open) then
      return true
    end
    local closer = find_first(line, close, opener[2] + 1)
    if closer then
      if closer[2] < col then
        return false
      end
      set_line(buf, row, remove_inline(line, opener[1], opener[2], closer[1], closer[2]))
      return true
    end

    local close_row, close_s, close_e = find_closer_below(buf, row, open, close, line_token)
    if close_row then
      apply_multiline(buf, row, opener[1], opener[2], close_row, close_s, close_e)
      return true
    end
    return false
  end

  local open_row, open_s, open_e, extended = find_opener_above(buf, row, open, close, line_token)
  if not open_row then
    return false
  end
  if extended then
    return true
  end

  local close_row, close_s, close_e
  local here = find_first(line, close, col)
  if here then
    close_row, close_s, close_e = row, here[1], here[2]
  else
    close_row, close_s, close_e = find_closer_below(buf, row, open, close, line_token)
  end
  if not close_row then
    return false
  end

  apply_multiline(buf, open_row, open_s, open_e, close_row, close_s, close_e)
  return true
end

function M.toggle_normal()
  local buf = vim.api.nvim_get_current_buf()
  if not vim.bo[buf].modifiable then
    notify("Buffer is not modifiable", vim.log.levels.WARN)
    return
  end

  local cfg = resolve()
  if not cfg then
    notify("No comment syntax for this filetype", vim.log.levels.WARN)
    return
  end

  local cursor = vim.api.nvim_win_get_cursor(0)
  local row = cursor[1]
  local col = cursor[2] + 1
  local line_token = cfg.line and vim.trim(cfg.line) or nil

  if cfg.block then
    local open = vim.trim(cfg.block.open)
    local close = vim.trim(cfg.block.close)
    if uncomment_block(buf, row, col, open, close, line_token) then
      return
    end
  end

  if cfg.line then
    toggle_line(buf, row, cfg.line)
    return
  end

  if cfg.block then
    local line = get_line(buf, row)
    local open = vim.trim(cfg.block.open)
    local close = vim.trim(cfg.block.close)
    if line:find(open, 1, true) or line:find(close, 1, true) then
      notify("Cannot comment this line safely")
      return
    end
    comment_range(buf, row, row, cfg)
    return
  end

  notify("No comment around cursor")
end

return M
