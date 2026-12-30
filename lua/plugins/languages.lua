-- Languages, Treesitter, LSP, Mason & Formatting Flow
-- Tailored for C/C++/Assembly (Systems & RE), Python (Scripting/Backend/Security),
-- TypeScript/Web, Bash/Shell, Docker, and structured configs.

return {
  -- 1. Treesitter parsers
  {
    "nvim-treesitter/nvim-treesitter",
    opts_extend = { "ensure_installed" },
    opts = {
      ensure_installed = {
        "asm",
        "bash",
        "c",
        "cpp",
        "css",
        "diff",
        "dockerfile",
        "html",
        "http",
        "javascript",
        "json",
        "lua",
        "make",
        "markdown",
        "markdown_inline",
        "python",
        "regex",
        "sql",
        "toml",
        "tsx",
        "typescript",
        "vim",
        "vimdoc",
        "xml",
        "yaml",
      },
    },
  },

  -- 2. Mason: auto-install core LSPs, linters, formatters & debug adapters
  {
    "mason-org/mason.nvim",
    opts_extend = { "ensure_installed" },
    opts = {
      ensure_installed = {
        -- C / C++
        "clangd",
        "clang-format",
        "codelldb",
        -- Python
        "basedpyright",
        "ruff",
        "debugpy",
        -- Web / TypeScript
        "vtsls",
        "prettier",
        -- Shell / Lua / Docker
        "shellcheck",
        "shfmt",
        "stylua",
        "hadolint",
      },
    },
  },

  -- 3. LSP tuning (clangd tuned for OS / kernel / C++ networking projects)
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        clangd = {
          cmd = {
            "clangd",
            "--background-index",
            "--clang-tidy",
            "--header-insertion=iwyu",
            "--completion-style=detailed",
            "--function-arg-placeholders",
            "--fallback-style=llvm",
          },
        },
      },
    },
  },

  -- 4. Formatting via conform.nvim
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        c = { "clang-format" },
        cpp = { "clang-format" },
        python = { "ruff_format" },
        javascript = { "prettier" },
        typescript = { "prettier" },
        typescriptreact = { "prettier" },
        json = { "prettier" },
        yaml = { "prettier" },
        sh = { "shfmt" },
        bash = { "shfmt" },
        lua = { "stylua" },
      },
    },
  },
}
