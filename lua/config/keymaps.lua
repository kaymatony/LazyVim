-- Global keymaps (loaded automatically by LazyVim)
-- All custom bindings are scoped to avoid colliding with LazyVim defaults.

local map = vim.keymap.set

-- Better vertical navigation (keep cursor centered during search / page jumps)
map("n", "<C-d>", "<C-d>zz", { desc = "Half-page down (centered)" })
map("n", "<C-u>", "<C-u>zz", { desc = "Half-page up (centered)" })
map("n", "n", "nzzzv", { desc = "Next search match (centered)" })
map("n", "N", "Nzzzv", { desc = "Prev search match (centered)" })

-- Keep clipboard intact when pasting over a visual selection
map("x", "<leader>p", [["_dP]], { desc = "Paste without overwriting register" })

-- Select all & copy to system clipboard (familiar Ctrl+A / Ctrl+C ergonomics)
map("n", "<C-a>", "ggVG", { desc = "Select all" })
map("x", "<C-c>", '"+y', { desc = "Copy selection to system clipboard" })
map("n", "<leader>ya", "<cmd>%y+<CR>", { desc = "Copy entire file to system clipboard" })

-- Quick save & clear search highlight
map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })

-- Quickfix list navigation (useful for C/C++ build errors & Semgrep/grep results)
map("n", "]q", "<cmd>cnext<CR>zz", { desc = "Next quickfix item" })
map("n", "[q", "<cmd>cprev<CR>zz", { desc = "Prev quickfix item" })

-- Security / Systems custom commands under <leader>S
map("n", "<leader>Sh", "<cmd>SecHash<CR>", { desc = "Hash current file (SHA-256 / MD5)" })
map("n", "<leader>Sn", "<cmd>SecEntropy<CR>", { desc = "Shannon entropy of current file" })
map("n", "<leader>Si", "<cmd>SecBinInfo<CR>", { desc = "Binary triage (file / readelf / checksec)" })
map("n", "<leader>Ss", "<cmd>SecStrings<CR>", { desc = "Extract printable strings" })
map("n", "<leader>Sg", "<cmd>SecAuditSinks<CR>", { desc = "Scan workspace for dangerous sinks" })
map({ "n", "v" }, "<leader>Sj", ":SecJwtDecode<CR>", { desc = "Decode JWT token" })
map({ "n", "v" }, "<leader>Se", ":SecBase64Encode<CR>", { desc = "Base64 encode selection/line" })
map({ "n", "v" }, "<leader>Sd", ":SecBase64Decode<CR>", { desc = "Base64 decode selection/line" })
map({ "n", "v" }, "<leader>Su", ":SecUrlEncode<CR>", { desc = "URL encode selection/line" })
map({ "n", "v" }, "<leader>SU", ":SecUrlDecode<CR>", { desc = "URL decode selection/line" })
map("n", "<leader>Sa", "<cmd>SecBuildAsan<CR>", { desc = "Compile C/C++ with ASan + UBSan" })
