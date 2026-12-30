-- Cybersecurity, Reverse Engineering, Web AppSec & Patch Auditing Flow:
-- - hex.nvim: inspect and patch raw bytes directly inside Neovim (RE / Forensics / Misc)
-- - kulala.nvim: execute .http/.rest requests for Web Security & API testing
-- - diffview.nvim: side-by-side Git diff & file history for CVE patch / variant analysis

return {
  -- 1. Hex viewer/editor (requires `xxd` on PATH)
  {
    "RaafatTurki/hex.nvim",
    cmd = { "HexToggle", "HexDump", "HexAssemble" },
    keys = {
      { "<leader>Sx", "<cmd>HexToggle<CR>", desc = "Toggle Hex view (hex.nvim)" },
    },
    opts = {},
  },

  -- 2. Native HTTP client for .http / .rest files (Web Security & API debugging)
  {
    "mistweaverco/kulala.nvim",
    ft = { "http", "rest" },
    keys = {
      {
        "<leader>Rs",
        function()
          require("kulala").run()
        end,
        desc = "Send HTTP request",
      },
      {
        "<leader>Ra",
        function()
          require("kulala").run_all()
        end,
        desc = "Send all HTTP requests",
      },
      {
        "<leader>Rp",
        function()
          require("kulala").inspect()
        end,
        desc = "Inspect HTTP request",
      },
    },
    opts = {
      default_view = "body",
      default_env = "dev",
    },
  },

  -- 3. Side-by-side Git diff & commit history viewer (CVE patch diffing & PR review)
  {
    "sindrets/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewToggleFiles", "DiffviewFileHistory" },
    keys = {
      { "<leader>gv", "<cmd>DiffviewOpen<CR>", desc = "Git Diffview (Open)" },
      { "<leader>gH", "<cmd>DiffviewFileHistory %<CR>", desc = "Git File History (Diffview)" },
    },
    opts = {
      enhanced_diff_hl = true,
    },
  },

  -- 4. Security Audit Comment Tags (extends LazyVim's built-in todo-comments.nvim)
  -- Mark findings inline with `VULN:`, `AUDIT:`, `SINK:`, or `POC:` and jump via <leader>st
  {
    "folke/todo-comments.nvim",
    opts = {
      keywords = {
        VULN = { icon = " ", color = "error", alt = { "CVE", "EXPLOIT" } },
        AUDIT = { icon = " ", color = "warning", alt = { "CHECK", "REVIEW" } },
        SINK = { icon = " ", color = "warning" },
        POC = { icon = " ", color = "info" },
      },
    },
  },
}
