-- Autocommands (loaded automatically by LazyVim)

local augroup = vim.api.nvim_create_augroup
local autocmd = vim.api.nvim_create_autocmd

-- Filetype-specific indentation for systems & security work
local ft_group = augroup("kaymatony_filetype_indent", { clear = true })

autocmd("FileType", {
  group = ft_group,
  pattern = { "c", "cpp", "python", "asm", "nasm" },
  callback = function()
    vim.opt_local.tabstop = 4
    vim.opt_local.shiftwidth = 4
    vim.opt_local.softtabstop = 4
  end,
})

autocmd("FileType", {
  group = ft_group,
  pattern = { "make", "gitconfig" },
  callback = function()
    vim.opt_local.expandtab = false
    vim.opt_local.tabstop = 4
    vim.opt_local.shiftwidth = 4
  end,
})

-- Treat .http and .rest files cleanly for kulala.nvim
vim.filetype.add({
  extension = {
    http = "http",
    rest = "http",
    yara = "yara",
    yar = "yara",
  },
})

-- Disable spellcheck and enable wrap for Markdown / writeups
autocmd("FileType", {
  group = augroup("kaymatony_prose", { clear = true }),
  pattern = { "markdown", "text" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
    vim.opt_local.colorcolumn = ""
  end,
})

-- Close auxiliary scratch / help / quickfix windows cleanly with 'q'
autocmd("FileType", {
  group = augroup("kaymatony_close_with_q", { clear = true }),
  pattern = { "qf", "help", "man", "lspinfo", "checkhealth", "sec-preview" },
  callback = function(event)
    vim.bo[event.buf].buflisted = false
    vim.keymap.set("n", "q", "<cmd>close<CR>", { buffer = event.buf, silent = true })
  end,
})
