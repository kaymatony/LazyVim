-- UI & Visual Flow: Minimalist dark palette (Kanagawa Dragon), snappy Snacks dashboard,
-- custom which-key groups, and smooth blink.cmp cmdline navigation.

return {
  -- 1. Kanagawa colorscheme (low-glare dark palette suitable for long audit/coding sessions)
  {
    "rebelot/kanagawa.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      compile = false,
      undercurl = true,
      commentStyle = { italic = true },
      functionStyle = {},
      keywordStyle = { italic = false },
      statementStyle = { bold = true },
      transparent = false,
      theme = "dragon",
      background = {
        dark = "dragon",
        light = "lotus",
      },
    },
  },

  -- Tell LazyVim to activate Kanagawa by default
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "kanagawa",
    },
  },

  -- 2. Snacks.nvim: minimalist dashboard + bigfile/quickfile utilities
  {
    "folke/snacks.nvim",
    opts = {
      bigfile = { enabled = true },
      quickfile = { enabled = true },
      statuscolumn = { enabled = true },
      words = { enabled = true },
      image = { enabled = false }, -- disable inline image probing when not needed
      dashboard = {
        enabled = true,
        preset = {
          header = table.concat({
            "██╗  ██╗ █████╗ ██╗   ██╗███╗   ███╗ █████╗ ████████╗ ██████╗ ███╗   ██╗██╗   ██╗",
            "██║ ██╔╝██╔══██╗╚██╗ ██╔╝████╗ ████║██╔══██╗╚══██╔══╝██╔═══██╗████╗  ██║╚██╗ ██╔╝",
            "█████╔╝ ███████║ ╚████╔╝ ██╔████╔██║███████║   ██║   ██║   ██║██╔██╗ ██║ ╚████╔╝ ",
            "██╔═██╗ ██╔══██║  ╚██╔╝  ██║╚██╔╝██║██╔══██║   ██║   ██║   ██║██║╚██╗██║  ╚██╔╝  ",
            "██║  ██╗██║  ██║   ██║   ██║ ╚═╝ ██║██║  ██║   ██║   ╚██████╔╝██║ ╚████║   ██║   ",
            "╚═╝  ╚═╝╚═╝  ╚═╝   ╚═╝   ╚═╝     ╚═╝╚═╝  ╚═╝   ╚═╝    ╚═════╝ ╚═╝  ╚═══╝   ╚═╝   ",
            "                 Systems  •  Web  •  Forensics  •  Reverse Engineering            ",
          }, "\n"),
          keys = {
            { icon = " ", key = "f", desc = "Find File", action = ":lua Snacks.dashboard.pick('files')" },
            { icon = " ", key = "g", desc = "Live Grep", action = ":lua Snacks.dashboard.pick('live_grep')" },
            { icon = " ", key = "r", desc = "Recent Files", action = ":lua Snacks.dashboard.pick('oldfiles')" },
            { icon = " ", key = "n", desc = "New File", action = ":ene | startinsert" },
            { icon = " ", key = "s", desc = "Restore Session", section = "session" },
            { icon = " ", key = "c", desc = "Config", action = ":lua Snacks.dashboard.pick('files', {cwd = vim.fn.stdpath('config')})" },
            { icon = "󰒲 ", key = "L", desc = "Lazy Plugins", action = ":Lazy" },
            { icon = " ", key = "q", desc = "Quit", action = ":qa" },
          },
        },
      },
    },
  },

  -- 3. Which-Key: register custom group names cleanly
  {
    "folke/which-key.nvim",
    opts = {
      preset = "helix",
      spec = {
        { "<leader>S", group = "security" },
        { "<leader>R", group = "rest / http" },
        { "<leader>h", group = "harpoon" },
        { "<leader>a", group = "ai / antigravity" },
      },
    },
  },

  -- 4. Blink.cmp: allow Down/Up/Tab to scroll cmdline menu and Enter to accept & run
  {
    "saghen/blink.cmp",
    opts = {
      cmdline = {
        keymap = {
          preset = "none",
          ["<Tab>"] = { "select_next", "fallback" },
          ["<S-Tab>"] = { "select_prev", "fallback" },
          ["<Down>"] = { "select_next", "fallback" },
          ["<Up>"] = { "select_prev", "fallback" },
          ["<C-n>"] = { "select_next", "fallback" },
          ["<C-p>"] = { "select_prev", "fallback" },
          ["<CR>"] = { "accept_and_enter", "fallback" },
          ["<C-y>"] = { "select_and_accept", "fallback" },
          ["<C-e>"] = { "cancel", "fallback" },
        },
        completion = {
          menu = { auto_show = true },
          list = {
            selection = {
              preselect = false,
              auto_insert = true,
            },
          },
        },
      },
    },
  },

  -- 5. Render-Markdown: disable LaTeX math renderer to avoid missing pdflatex/utftex warnings
  {
    "MeanderingProgrammer/render-markdown.nvim",
    optional = true,
    opts = {
      latex = { enabled = false },
    },
  },
}
