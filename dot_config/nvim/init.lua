-- Neovim config (nvim 0.13). Plugins are managed by the built-in vim.pack. Cheat sheet: README.md
--   :packupdate        review and apply plugin updates (:write to confirm)
--   :Mason             manage LSP servers / formatters
--   :checkhealth       diagnose problems
vim.loader.enable()

vim.g.mapleader = ' '
vim.g.maplocalleader = '\\'

require('config.options')
require('config.filetypes')
require('config.keymaps')
require('config.autocmds')
require('config.pack')
