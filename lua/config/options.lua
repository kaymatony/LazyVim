-- Core Neovim options (loaded automatically by LazyVim before plugins)

local opt = vim.opt

-- Snappy, zero-distraction UX (disable smooth scroll / UI animations)
vim.g.snacks_animate = false

-- Use blink.cmp as default completion engine (LazyVim v14+/v15+ standard)
vim.g.lazyvim_cmp = "blink.cmp"

-- Use LazyVim's modern snacks picker by default
vim.g.lazyvim_picker = "snacks"

-- Prefer basedpyright + ruff for Python (faster type checking & linting)
vim.g.lazyvim_python_lsp = "basedpyright"
vim.g.lazyvim_python_ruff = "ruff"

-- Line numbers & visual guides
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.signcolumn = "yes"
opt.colorcolumn = "100"
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.wrap = false

-- Indentation defaults (overridden per filetype in autocmds.lua)
opt.expandtab = true
opt.shiftwidth = 2
opt.tabstop = 2
opt.softtabstop = 2
opt.smartindent = true

-- Search behavior
opt.ignorecase = true
opt.smartcase = true
opt.inccommand = "split" -- live preview for :substitute

-- Persistent undo history (pairs with undotree)
opt.undofile = true
opt.undolevels = 10000
opt.swapfile = false
opt.backup = false

-- Splits & clipboard
opt.splitright = true
opt.splitbelow = true
opt.clipboard = "unnamedplus"

-- Native WSL2 <-> Windows clipboard bridge (uses built-in clip.exe & PowerShell)
if vim.fn.has("wsl") == 1 then
  vim.g.clipboard = {
    name = "WslClipboard",
    copy = {
      ["+"] = "clip.exe",
      ["*"] = "clip.exe",
    },
    paste = {
      ["+"] = 'powershell.exe -NoProfile -c [Console]::Out.Write($(Get-Clipboard -Raw).tostring().replace("`r", ""))',
      ["*"] = 'powershell.exe -NoProfile -c [Console]::Out.Write($(Get-Clipboard -Raw).tostring().replace("`r", ""))',
    },
    cache_enabled = 0,
  }
end

-- Show subtle whitespace markers when inspecting binary/protocol/config files
opt.list = true
opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

-- Disable unused legacy remote plugin providers (silences :checkhealth warnings)
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0
vim.g.loaded_node_provider = 0
vim.g.loaded_python3_provider = 0

-- Faster diagnostics & CursorHold responsiveness
opt.updatetime = 200
opt.timeoutlen = 300
