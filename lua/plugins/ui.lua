-- UI & Visual Flow: Minimalist dark palette (Kanagawa Dragon), snappy Snacks dashboard,
-- and custom which-key group labels.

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
      },
    },
  },
}
