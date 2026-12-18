-- Format on save via conform; falls back to the LSP formatter when no
-- formatter is configured or installed. <leader>uf toggles autoformat.
require('conform').setup({
  formatters_by_ft = {
    lua = { 'stylua' },
    sh = { 'shfmt' },
    bash = { 'shfmt' },
    python = { 'ruff_organize_imports', 'ruff_format' },
    go = { 'goimports', 'gofmt' },
    rust = { 'rustfmt' },
    php = { 'pint' }, -- Laravel Pint (vendor/bin/pint) when the project has it
    javascript = { 'prettierd', 'prettier', stop_after_first = true },
    typescript = { 'prettierd', 'prettier', stop_after_first = true },
    javascriptreact = { 'prettierd', 'prettier', stop_after_first = true },
    typescriptreact = { 'prettierd', 'prettier', stop_after_first = true },
    css = { 'prettierd', 'prettier', stop_after_first = true },
    scss = { 'prettierd', 'prettier', stop_after_first = true },
    html = { 'prettierd', 'prettier', stop_after_first = true },
    json = { 'prettierd', 'prettier', stop_after_first = true },
    jsonc = { 'prettierd', 'prettier', stop_after_first = true },
    yaml = { 'prettierd', 'prettier', 'yamlfmt', stop_after_first = true }, -- also yaml.docker-compose
    markdown = { 'prettierd', 'prettier', stop_after_first = true },
  },
  default_format_opts = { lsp_format = 'fallback' },
  format_on_save = function(buf)
    if vim.g.autoformat == false or vim.b[buf].autoformat == false then return end
    return { timeout_ms = 1000 }
  end,
})

vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"

vim.keymap.set(
  { 'n', 'x' },
  '<leader>cf',
  function() require('conform').format({ async = true }) end,
  { desc = 'Format' }
)

Snacks.toggle
  .new({
    id = 'autoformat',
    name = 'Format on save',
    get = function() return vim.g.autoformat ~= false end,
    set = function(state) vim.g.autoformat = state end,
  })
  :map('<leader>uf')
