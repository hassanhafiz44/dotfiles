require('tokyonight').setup({
  style = 'night',
  on_highlights = function(hl, c)
    -- 'pumborder' (nvim 0.13) draws PmenuBorder, which links to Pmenu by default.
    hl.PmenuBorder = { fg = c.border_highlight, bg = c.bg_popup }
    hl.FloatTitle = { fg = c.blue, bg = c.bg_float, bold = true }
    hl.FloatFooter = { fg = c.comment, bg = c.bg_float }
  end,
})
vim.cmd.colorscheme('tokyonight')

-- Icons (mocks nvim-web-devicons for plugins that expect it)
require('mini.icons').setup()
MiniIcons.mock_nvim_web_devicons()

require('mini.statusline').setup()
-- Open buffers as tabs (<S-h> / <S-l> follow its order); [+] marks unsaved ones.
require('mini.tabline').setup({
  format = function(buf_id, label)
    local suffix = vim.bo[buf_id].modified and '[+] ' or ''
    return MiniTabline.default_format(buf_id, label) .. suffix
  end,
})

-- Render markdown in the buffer (headings, lists, checkboxes, tables, code);
-- the cursor line shows raw text. h1 and h2 get a border line.
require('render-markdown').setup({
  heading = { border = { true, true, false, false, false, false } },
})

require('snacks').setup({
  bigfile = { enabled = true }, -- disable heavy features on huge files
  explorer = { enabled = true },
  indent = { enabled = true },
  input = { enabled = true },
  notifier = { enabled = true },
  picker = { enabled = true, sources = { files = { hidden = true }, grep = { hidden = true } } },
  quickfile = { enabled = true },
  scope = { enabled = true },
  statuscolumn = { enabled = true },
  -- <C-/> popup; hiding keeps the shell running
  terminal = { win = { position = 'float', border = vim.o.winborder } },
  words = { enabled = true }, -- highlight / jump between LSP references
})

local map = vim.keymap.set
local P = function(name, opts)
  return function() Snacks.picker[name](opts) end
end

-- Find
map('n', '<leader><space>', P('smart'), { desc = 'Smart find files' })
map('n', '<leader>/', P('grep'), { desc = 'Grep project' })
map('n', '<leader>,', P('buffers'), { desc = 'Buffers' })
map('n', '<leader>:', P('command_history'), { desc = 'Command history' })
map('n', '<leader>e', function() Snacks.explorer() end, { desc = 'File explorer' })
map('n', '<leader>ff', P('files'), { desc = 'Find files' })
map('n', '<leader>fr', P('recent'), { desc = 'Recent files' })
map(
  'n',
  '<leader>fc',
  P('files', { cwd = vim.fn.stdpath('config') }),
  { desc = 'Find config file' }
)
-- Search
map({ 'n', 'x' }, '<leader>sw', P('grep_word'), { desc = 'Grep word / selection' })
map('n', '<leader>sb', P('lines'), { desc = 'Buffer lines' })
map('n', '<leader>sh', P('help'), { desc = 'Help pages' })
map('n', '<leader>sk', P('keymaps'), { desc = 'Keymaps' })
map('n', '<leader>sc', P('commands'), { desc = 'Commands' })
map('n', '<leader>sd', P('diagnostics'), { desc = 'Diagnostics' })
map('n', '<leader>sD', P('diagnostics_buffer'), { desc = 'Buffer diagnostics' })
map('n', '<leader>sm', P('marks'), { desc = 'Marks' })
map('n', '<leader>su', P('undo'), { desc = 'Undo history' })
map('n', '<leader>sr', P('resume'), { desc = 'Resume last picker' })
map('n', '<leader>uC', P('colorschemes'), { desc = 'Colorschemes' })
-- Git
map('n', '<leader>gs', P('git_status'), { desc = 'Git status' })
map('n', '<leader>gl', P('git_log'), { desc = 'Git log' })
map('n', '<leader>gb', P('git_branches'), { desc = 'Git branches' })
map({ 'n', 'x' }, '<leader>gB', function() Snacks.gitbrowse() end, { desc = 'Open in browser' })
if vim.fn.executable('lazygit') == 1 then
  map('n', '<leader>gg', function() Snacks.lazygit() end, { desc = 'Lazygit' })
end
-- Misc
map('n', '<leader>bd', function() Snacks.bufdelete() end, { desc = 'Delete buffer' })
map('n', '<leader>bo', function() Snacks.bufdelete.other() end, { desc = 'Delete other buffers' })
map('n', '<leader>un', function() Snacks.notifier.hide() end, { desc = 'Dismiss notifications' })
map(
  'n',
  '<leader>n',
  function() Snacks.notifier.show_history() end,
  { desc = 'Notification history' }
)
map({ 'n', 't' }, '<C-/>', function() Snacks.terminal() end, { desc = 'Toggle terminal' })
map({ 'n', 't' }, '<C-_>', function() Snacks.terminal() end, { desc = 'which_key_ignore' }) -- <C-/> in some terminals

-- Toggles: which-key shows each one's current state, and switching notifies.
-- (<leader>uf format on save is in plugins/format.lua.)
Snacks.toggle.option('wrap', { name = 'Line wrap' }):map('<leader>uw')
Snacks.toggle.option('spell', { name = "Built-in 'spell'" }):map('<leader>us')
Snacks.toggle.diagnostics():map('<leader>ud')
Snacks.toggle.inlay_hints():map('<leader>uh')
Snacks.toggle
  .new({
    id = 'grammar',
    name = 'Grammar check (harper)',
    get = function() return vim.lsp.is_enabled('harper_ls') end,
    set = function(state) vim.lsp.enable('harper_ls', state) end,
  })
  :map('<leader>ug')
Snacks.toggle
  .new({
    id = 'render_markdown',
    name = 'Markdown rendering (buffer)',
    get = function() return require('render-markdown').get(vim.api.nvim_get_current_buf()) end,
    set = function(state) require('render-markdown').set_buf(state) end,
  })
  :map('<leader>um')

local wk = require('which-key')
-- The helix preset hardcodes border = 'rounded'; follow 'winborder' instead.
wk.setup({
  preset = 'helix',
  win = { border = vim.o.winborder ~= '' and vim.o.winborder or 'none' },
})
wk.add({
  { '<leader>b', group = 'buffer' },
  { '<leader>c', group = 'code' },
  { '<leader>f', group = 'find' },
  { '<leader>g', group = 'git' },
  { '<leader>h', group = 'hunk' },
  { '<leader>q', group = 'quit' },
  { '<leader>s', group = 'search' },
  { '<leader>u', group = 'toggle' },
  { '<leader>x', group = 'diagnostics' },
})
