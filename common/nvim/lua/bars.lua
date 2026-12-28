-- Status line and open-file tabs, in the spirit of the Windows 95 bar in linux/waybar.
local M = {}
_G.Bars = M

local modes = {
  n = "NORMAL", i = "INSERT", v = "VISUAL", V = "V-LINE", ["\22"] = "V-BLOCK",
  c = "COMMAND", R = "REPLACE", s = "SELECT", S = "S-LINE", t = "TERMINAL",
}

local function escape(text) return (text:gsub("%%", "%%%%")) end

function M.status()
  local mode = modes[vim.api.nvim_get_mode().mode:sub(1, 1)] or "NORMAL"
  if vim.bo.filetype == "start" then return "%#BarMode# NVIM %#StatusLine#" end

  local count = vim.diagnostic.count(0)
  local errors, warnings = count[vim.diagnostic.severity.ERROR], count[vim.diagnostic.severity.WARN]
  local line, last = vim.fn.line("."), vim.fn.line("$")
  local filled = math.floor(8 * line / last + 0.5)

  return table.concat({
    "%#BarMode# ", mode, " %#StatusLine# %f%{&modified ? ' *' : ''}%{&readonly ? ' [read only]' : ''} ",
    "%=",
    errors and ("%#BarError#E " .. errors .. "  ") or "",
    warnings and ("%#BarWarn#W " .. warnings .. "  ") or "",
    "%#BarMuted#%{&filetype}  %#StatusLine#%l:%c  ",
    "%#BarScroll#", ("■"):rep(filled), "%#BarMuted#", ("·"):rep(8 - filled), " ",
  })
end

function M.open(buf) vim.api.nvim_set_current_buf(buf) end

function M.tabs()
  local current, names, bufs = vim.api.nvim_get_current_buf(), {}, {}
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.bo[buf].buflisted then
      local name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(buf), ":t")
      names[name] = (names[name] or 0) + 1
      bufs[#bufs + 1] = { id = buf, name = name }
    end
  end

  local out = {}
  for _, buf in ipairs(bufs) do
    local name = buf.name == "" and "untitled" or buf.name
    if buf.name ~= "" and names[buf.name] > 1 then -- two mod.rs: show the folder too
      name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(buf.id), ":h:t") .. "/" .. name
    end
    local active = buf.id == current
    out[#out + 1] = ("%%%d@v:lua.Bars.open@%s%s%s%s "):format(
      buf.id,
      active and "%#TabEdgeSel#▌" or "%#TabEdge#│",
      active and "%#TabLineSel#" or "%#TabLine#",
      escape(name),
      vim.bo[buf.id].modified and " *" or ""
    )
  end
  return table.concat(out) .. "%X%#TabEdge#│%#TabLineFill#"
end

vim.o.statusline = "%!v:lua.Bars.status()"
vim.o.tabline = "%!v:lua.Bars.tabs()"
vim.o.showtabline = 2
vim.api.nvim_create_autocmd("DiagnosticChanged", { callback = function() vim.cmd.redrawstatus() end })

return M
