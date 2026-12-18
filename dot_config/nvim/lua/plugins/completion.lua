require('lazydev').setup({
  integrations = { cmp = false }, -- blink.cmp is used; avoids an error probing for nvim-cmp
  library = {
    { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
    { path = 'snacks.nvim', words = { 'Snacks' } },
    { path = 'mini.nvim', words = { 'Mini%w+' } },
  },
})

require('blink.cmp').setup({
  -- <Tab>/<CR>/<C-y> accept (first item is preselected), <C-n>/<C-p> or arrows
  -- select, <C-e> close, <C-space> open/docs. With no menu open, <Tab>/<S-Tab>
  -- jump through snippet placeholders, otherwise insert a normal tab/newline.
  keymap = {
    preset = 'super-tab',
    ['<CR>'] = { 'accept', 'fallback' },
    ['<C-y>'] = { 'select_and_accept', 'fallback' },
  },
  appearance = { nerd_font_variant = 'mono' },
  completion = {
    -- Borders are left unset on purpose: blink follows 'winborder' (nil = default).
    documentation = { auto_show = true, auto_show_delay_ms = 300 },
    menu = {
      draw = {
        treesitter = { 'lsp' },
        -- icon | label + description | dim kind name on the right
        columns = { { 'kind_icon' }, { 'label', 'label_description', gap = 1 }, { 'kind' } },
        components = {
          -- Same icons and colors as mini.icons uses elsewhere (explorer, picker).
          kind_icon = {
            text = function(ctx)
              return (require('mini.icons').get('lsp', ctx.kind)) .. ctx.icon_gap
            end,
            highlight = function(ctx) return select(2, require('mini.icons').get('lsp', ctx.kind)) end,
          },
          kind = {
            highlight = function(ctx) return select(2, require('mini.icons').get('lsp', ctx.kind)) end,
          },
        },
      },
    },
  },
  signature = { enabled = true },
  sources = {
    default = { 'lazydev', 'lsp', 'path', 'snippets', 'buffer' },
    providers = {
      lazydev = { name = 'LazyDev', module = 'lazydev.integrations.blink', score_offset = 100 },
    },
  },
  fuzzy = { implementation = 'prefer_rust_with_warning' },
})
