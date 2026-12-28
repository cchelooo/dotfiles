-- Start screen: only when Neovim opens without a file. The art is linux/fastfetch/lain.txt.
local keys = { { "f", "find file" }, { "o", "recent files" }, { "e", "explorer" }, { "i", "new file" }, { "q", "quit" } }
local leader = { f = " ff", o = " fo", e = " e" }

local function draw(buf, win)
  local width, height = vim.api.nvim_win_get_width(win), vim.api.nvim_win_get_height(win)
  local rows = {} -- each row: list of { text, highlight }
  if height >= 31 then
    for line in io.lines(vim.fn.stdpath("config") .. "/lain.txt") do
      rows[#rows + 1] = { { line, "StartArt" } }
    end
    rows[#rows + 1] = {}
  end
  rows[#rows + 1] = { { "Close the world. ", "StartQuote" }, { "txen eht nepO", "StartMuted" } }
  rows[#rows + 1] = {}
  for _, key in ipairs(keys) do
    rows[#rows + 1] = { { key[1], "StartKey" }, { ("  %-14s"):format(key[2]), "Normal" } }
  end

  local lines, marks = {}, {}
  for _ = 1, math.max(0, math.floor((height - #rows) / 2)) do lines[#lines + 1] = "" end
  for _, row in ipairs(rows) do
    local text = ""
    for _, part in ipairs(row) do text = text .. part[1] end
    local pad = math.max(0, math.floor((width - vim.fn.strdisplaywidth(text)) / 2))
    local col = pad
    for _, part in ipairs(row) do
      marks[#marks + 1] = { #lines, col, col + #part[1], part[2] }
      col = col + #part[1]
    end
    lines[#lines + 1] = (" "):rep(pad) .. text
  end

  local ns = vim.api.nvim_create_namespace("start")
  vim.bo[buf].modifiable = true
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false
  vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
  for _, m in ipairs(marks) do
    vim.api.nvim_buf_set_extmark(buf, ns, m[1], m[2], { end_col = m[3], hl_group = m[4] })
  end
end

vim.api.nvim_create_autocmd("VimEnter", {
  callback = function()
    local empty = vim.api.nvim_buf_line_count(0) == 1 and vim.api.nvim_get_current_line() == ""
    if vim.fn.argc() > 0 or vim.api.nvim_buf_get_name(0) ~= "" or not empty or vim.bo.modified then return end

    local buf, win, unused = vim.api.nvim_create_buf(false, true), vim.api.nvim_get_current_win(), vim.api.nvim_get_current_buf()
    vim.bo[buf].bufhidden = "wipe"
    vim.api.nvim_win_set_buf(win, buf)
    vim.api.nvim_buf_delete(unused, {})
    for option, value in pairs({
      number = false, relativenumber = false, cursorline = false, signcolumn = "no", fillchars = "eob: ", list = false,
    }) do
      vim.api.nvim_set_option_value(option, value, { scope = "local", win = win })
    end
    vim.o.showtabline = 0
    vim.bo[buf].filetype = "start"
    draw(buf, win)

    for key, action in pairs(leader) do
      vim.keymap.set("n", key, action:gsub(" ", "<Leader>", 1), { buffer = buf, remap = true, nowait = true })
    end
    vim.keymap.set("n", "i", "<Cmd>enew<CR>i", { buffer = buf, nowait = true })
    vim.keymap.set("n", "q", "<Cmd>quit<CR>", { buffer = buf, nowait = true })

    vim.api.nvim_create_autocmd("VimResized", { buffer = buf, callback = function() draw(buf, win) end })
    vim.api.nvim_create_autocmd("BufWipeout", { buffer = buf, once = true, callback = function() vim.o.showtabline = 2 end })
  end,
})
