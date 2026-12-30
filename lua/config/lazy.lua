-- Bootstrap lazy.nvim automatically on first launch
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "--branch=stable",
    lazyrepo,
    lazypath,
  })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  spec = {
    -- 1. LazyVim core distribution
    { "LazyVim/LazyVim", import = "lazyvim.plugins" },

    -- 2. Language & core extras (declared explicitly so the repo is self-contained)
    { import = "lazyvim.plugins.extras.lang.clangd" },
    { import = "lazyvim.plugins.extras.lang.python" },
    { import = "lazyvim.plugins.extras.lang.typescript" },
    { import = "lazyvim.plugins.extras.lang.json" },
    { import = "lazyvim.plugins.extras.lang.yaml" },
    { import = "lazyvim.plugins.extras.lang.docker" },
    { import = "lazyvim.plugins.extras.lang.markdown" },
    { import = "lazyvim.plugins.extras.dap.core" },
    { import = "lazyvim.plugins.extras.editor.overseer" },

    -- 3. Custom modular plugin flows under lua/plugins/
    { import = "plugins" },
  },
  defaults = {
    lazy = false,
    version = false, -- track latest stable commits for Neovim >= 0.11
  },
  install = { colorscheme = { "kanagawa", "habamax" } },
  checker = {
    enabled = true,
    notify = false, -- check silently without noisy startup popups
  },
  rocks = {
    enabled = false, -- no plugins in this config require luarocks/hererocks
  },
  performance = {
    rtp = {
      disabled_plugins = {
        "gzip",
        "tarPlugin",
        "tohtml",
        "tutor",
        "zipPlugin",
      },
    },
  },
})

-- Load custom native security / systems helper commands
require("security.commands").setup()
