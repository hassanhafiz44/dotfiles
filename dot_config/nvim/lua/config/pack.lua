-- Plugin list. Installed on first start; versions pinned in nvim-pack-lock.json.
local gh = function(repo) return 'https://github.com/' .. repo end

-- Build hooks must be registered before vim.pack.add().
vim.api.nvim_create_autocmd('PackChanged', {
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if name == 'nvim-treesitter' and kind == 'update' then
      if not ev.data.active then vim.cmd.packadd('nvim-treesitter') end
      vim.cmd('TSUpdate')
    end
  end,
})

vim.pack.add({
  gh('folke/tokyonight.nvim'),
  gh('nvim-mini/mini.nvim'),
  gh('folke/snacks.nvim'),
  gh('folke/which-key.nvim'),
  { src = gh('nvim-treesitter/nvim-treesitter'), version = 'main' },
  gh('mason-org/mason.nvim'),
  gh('mason-org/mason-lspconfig.nvim'),
  gh('neovim/nvim-lspconfig'),
  gh('folke/lazydev.nvim'),
  gh('rafamadriz/friendly-snippets'),
  { src = gh('saghen/blink.cmp'), version = vim.version.range('1') }, -- tagged: prebuilt fuzzy binary
  gh('stevearc/conform.nvim'),
  gh('lewis6991/gitsigns.nvim'),
  gh('b0o/SchemaStore.nvim'),
  gh('MeanderingProgrammer/render-markdown.nvim'),
}, { confirm = false })

-- Order matters: UI first, then mason (puts its bin/ on PATH) before treesitter/LSP.
require('plugins.ui')
require('plugins.editor')
require('plugins.mason')
require('plugins.treesitter')
require('plugins.completion')
require('plugins.lsp')
require('plugins.format')
require('plugins.git')
