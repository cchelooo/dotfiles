-- Neovim config. Lives in dotfiles/common/nvim; ~/.config/nvim is a symlink to it.
-- Needs Neovim 0.12+: plugins, LSP and completion are built in. The only plugin is mini.nvim.
-- Press Space and wait to see the shortcuts.
vim.loader.enable()
vim.g.mapleader = " "

-- ── Options ─────────────────────────────────────────────────────────
local o = vim.o
o.termguicolors = true
o.number = true
o.relativenumber = true
o.cursorline = true
o.signcolumn = "yes"
o.scrolloff = 8
o.wrap = false
o.showmode = false -- the status line already shows it
o.laststatus = 3
o.winborder = "single" -- straight corners
o.pumborder = "single"
o.pumheight = 10
o.guicursor = "n-v-c-sm:block-Cursor,i-ci-ve:ver25-Cursor,r-cr-o:hor20-Cursor"
o.expandtab = true
o.shiftwidth = 4
o.tabstop = 4
o.softtabstop = -1
o.ignorecase = true -- search ignores case...
o.smartcase = true -- ...unless you type a capital letter
o.inccommand = "split" -- preview :s/old/new/ while typing
o.splitright = true
o.splitbelow = true
o.undofile = true -- undo survives closing the file
o.swapfile = false
o.confirm = true
o.updatetime = 250
o.timeoutlen = 400
o.clipboard = "unnamedplus" -- y and p use the system clipboard
o.shortmess = o.shortmess .. "Ic"
vim.g.loaded_netrwPlugin = 1 -- mini.files replaces it
vim.g.rust_recommended_style = 1

vim.cmd.colorscheme("bone")

-- ── Plugin ──────────────────────────────────────────────────────────
-- Update with :lua vim.pack.update()
vim.pack.add({ { src = "https://github.com/nvim-mini/mini.nvim", version = "stable" } }, { confirm = false })

require("mini.pairs").setup({ -- closes (), [], {}, "" and ``
  mappings = {
    -- Not after a letter, & or <, so Rust lifetimes ('a) are left alone
    ["'"] = { neigh_pattern = "[^%a\\&<+ ]." },
  },
})
require("mini.diff").setup({ view = { style = "sign", signs = { add = "│", change = "│", delete = "_" } } })
require("mini.extra").setup()

local function center()
  local height, width = math.floor(0.6 * o.lines), math.floor(0.7 * o.columns)
  return {
    anchor = "NW", height = height, width = width,
    row = math.floor(0.5 * (o.lines - height)), col = math.floor(0.5 * (o.columns - width)),
  }
end
local plain = function(buf, items, query) require("mini.pick").default_show(buf, items, query, { show_icons = false }) end
require("mini.pick").setup({ window = { config = center, prompt_prefix = "> " }, source = { show = plain } })
require("mini.files").setup({
  content = { prefix = function(entry) return entry.fs_type == "directory" and "+ " or "  ", "Directory" end },
  mappings = { go_in_plus = "<CR>", synchronize = "s" },
  windows = { preview = true, width_preview = 50 },
})
local clue = require("mini.clue")
clue.setup({
  triggers = {
    { mode = "n", keys = "<Leader>" }, { mode = "x", keys = "<Leader>" },
    { mode = "n", keys = "g" }, { mode = "x", keys = "g" },
    { mode = "n", keys = "[" }, { mode = "n", keys = "]" },
  },
  clues = { { mode = "n", keys = "<Leader>f", desc = "+Find" }, clue.gen_clues.g(), clue.gen_clues.square_brackets() },
  window = { delay = 400, config = { width = "auto" } },
})

require("bars")
require("start")

-- ── Completion ──────────────────────────────────────────────────────
-- Suggests while you type: the language server first, words from open files when it has nothing.
-- Also shows the arguments of the function you are calling.
-- Tab accepts, arrows or Ctrl+N/P choose, Enter is a new line unless you chose something.
o.complete = ".,w,b"
o.completeopt = "menuone,noselect,fuzzy"
require("mini.completion").setup({
  lsp_completion = {
    process_items = function(items, base)
      -- tsc also offers plain words, even the one you are typing: skip those
      items = vim.tbl_filter(function(item) return item.kind ~= vim.lsp.protocol.CompletionItemKind.Text end, items)
      return MiniCompletion.default_process_items(items, base, { filtersort = "fuzzy" })
    end,
  },
})
vim.lsp.config("*", { capabilities = MiniCompletion.get_lsp_capabilities() })

vim.keymap.set({ "i", "s" }, "<Tab>", function()
  if vim.fn.pumvisible() == 1 then
    return vim.fn.complete_info({ "selected" }).selected == -1 and "<C-n><C-y>" or "<C-y>"
  end
  if vim.snippet.active({ direction = 1 }) then return "<Cmd>lua vim.snippet.jump(1)<CR>" end
  return "<Tab>"
end, { expr = true, desc = "Accept suggestion or next field" })
vim.keymap.set({ "i", "s" }, "<S-Tab>", function()
  return vim.snippet.active({ direction = -1 }) and "<Cmd>lua vim.snippet.jump(-1)<CR>" or "<S-Tab>"
end, { expr = true, desc = "Previous field" })

-- ── Languages ───────────────────────────────────────────────────────
-- Rust: rust-analyzer. JavaScript and TypeScript: tsc 7. Python: ty. C and C++: clangd.
-- For another one, add its vim.lsp.config() here and its name to the list below.
vim.lsp.config("rust_analyzer", {
  cmd = { "rust-analyzer" },
  filetypes = { "rust" },
  root_dir = function(buf, start)
    local file = vim.api.nvim_buf_get_name(buf)
    -- Jumping into the standard library or a dependency reuses the running server
    if file:find("/.rustup/", 1, true) or file:find("/.cargo/registry/", 1, true) then
      local running = vim.lsp.get_clients({ name = "rust_analyzer" })[1]
      if running then return start(running.root_dir) end
    end
    start(vim.fs.root(buf, "Cargo.lock") or vim.fs.root(buf, "Cargo.toml"))
  end,
})
vim.lsp.config("typescript", {
  cmd = { "tsc", "--lsp", "--stdio" },
  filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
  root_markers = { { "tsconfig.json", "jsconfig.json", "package.json" }, ".git" },
})
vim.lsp.config("ty", {
  cmd = { "ty", "server" },
  filetypes = { "python" },
  root_markers = { { "ty.toml", "pyproject.toml", "requirements.txt" }, ".git" },
})
vim.lsp.config("clangd", {
  cmd = { "clangd" },
  filetypes = { "c", "cpp" },
  root_markers = { { ".clangd", "compile_commands.json", "compile_flags.txt" }, ".git" },
})
for _, name in ipairs({ "rust_analyzer", "typescript", "ty", "clangd" }) do
  if vim.fn.executable(vim.lsp.config[name].cmd[1]) == 1 then vim.lsp.enable(name) end
end

vim.diagnostic.config({
  virtual_text = { prefix = "■", spacing = 3 },
  severity_sort = true,
  signs = { text = { "E", "W", "I", "H" } },
})

local group = vim.api.nvim_create_augroup("config", {})
local on = function(event, opts)
  opts.group = group
  vim.api.nvim_create_autocmd(event, opts)
end

on("LspAttach", {
  callback = function(ev)
    local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))
    if client.name == "rust_analyzer" then -- only Rust has one official style; elsewhere use gq
      on("BufWritePre", {
        buffer = ev.buf,
        callback = function() vim.lsp.buf.format({ bufnr = ev.buf, id = client.id, timeout_ms = 2000 }) end,
      })
    end
  end,
})

-- ── Small things ────────────────────────────────────────────────────
on("TextYankPost", { callback = function() (vim.hl.hl_op or vim.hl.on_yank)({ higroup = "CurSearch", timeout = 120 }) end })
on("FileType", {
  pattern = { "lua", "json", "jsonc", "html", "css", "javascript", "typescript", "yaml" },
  callback = function() vim.bo.shiftwidth, vim.bo.tabstop = 2, 2 end,
})
on("BufReadPost", { -- reopen a file where you left it
  callback = function(ev)
    local line = vim.api.nvim_buf_get_mark(ev.buf, '"')[1]
    if line > 0 and line <= vim.api.nvim_buf_line_count(ev.buf) and vim.bo[ev.buf].filetype ~= "gitcommit" then
      vim.cmd('normal! g`"')
    end
  end,
})
-- Paint the terminal's own margin while Neovim is open, and give it back on exit.
-- kitty ignores the color while it is still starting, hence the short wait.
local tty = function(sequence) if #vim.api.nvim_list_uis() > 0 then vim.api.nvim_ui_send(sequence) end end
on({ "UIEnter", "VimResume" }, { callback = function() vim.defer_fn(function() tty("\27]11;#dcdacb\27\\") end, 100) end })
on({ "VimLeavePre", "VimSuspend" }, { callback = function() tty("\27]111\27\\") end })

-- ── Shortcuts ───────────────────────────────────────────────────────
local map = function(keys, action, desc, mode) vim.keymap.set(mode or "n", keys, action, { desc = desc }) end
local pick, extra = require("mini.pick").builtin, require("mini.extra").pickers

map("<Leader><Leader>", pick.buffers, "Open files")
map("<Leader>ff", pick.files, "File")
map("<Leader>fg", pick.grep_live, "Text in project")
map("<Leader>fo", extra.oldfiles, "Recent files")
map("<Leader>fd", extra.diagnostic, "Errors and warnings")
map("<Leader>fs", function() extra.lsp({ scope = "document_symbol" }) end, "Symbols in file")
map("<Leader>fh", pick.help, "Help")
map("<Leader>e", function()
  local files = require("mini.files")
  if files.close() then return end
  local name = vim.api.nvim_buf_get_name(0)
  files.open(vim.uv.fs_stat(name) and name or nil)
end, "Explorer")

map("gd", vim.lsp.buf.definition, "Go to definition")
map("<Leader>r", vim.lsp.buf.rename, "Rename")
map("<Leader>a", vim.lsp.buf.code_action, "Fix / code action", { "n", "x" })
map("<Leader>d", vim.diagnostic.open_float, "Show full error")
map("<Leader>i", function() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled()) end, "Inline types")

map("<Leader>w", "<Cmd>write<CR>", "Save")
map("<Leader>q", "<Cmd>quit<CR>", "Quit")
map("<Leader>x", "<Cmd>bdelete<CR>", "Close file")
map("<S-l>", "<Cmd>bnext<CR>", "Next file")
map("<S-h>", "<Cmd>bprevious<CR>", "Previous file")
map("<Esc>", "<Cmd>nohlsearch<CR>", "Clear search")
for _, key in ipairs({ "h", "j", "k", "l" }) do
  map("<C-" .. key .. ">", "<C-w>" .. key, "Move to window")
end
map("J", ":move '>+1<CR>gv=gv", "Move lines down", "x")
map("K", ":move '<-2<CR>gv=gv", "Move lines up", "x")
