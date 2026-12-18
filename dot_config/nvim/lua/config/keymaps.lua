-- Plugin-specific maps live next to each plugin in lua/plugins/.
local map = vim.keymap.set

map('n', '<Esc>', '<cmd>nohlsearch<CR>', { desc = 'Clear search highlight' })
map({ 'n', 'i', 'x', 's' }, '<C-s>', '<cmd>write<CR><Esc>', { desc = 'Save file' })
map('n', '<leader>qq', '<cmd>qa<CR>', { desc = 'Quit all' })

-- Move by visual line when no count is given
map({ 'n', 'x' }, 'j', "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })
map({ 'n', 'x' }, 'k', "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })

-- Windows
map('n', '<C-h>', '<C-w>h', { desc = 'Window left' })
map('n', '<C-j>', '<C-w>j', { desc = 'Window down' })
map('n', '<C-k>', '<C-w>k', { desc = 'Window up' })
map('n', '<C-l>', '<C-w>l', { desc = 'Window right' })
map('n', '<C-Up>', '<cmd>resize +2<CR>', { desc = 'Taller window' })
map('n', '<C-Down>', '<cmd>resize -2<CR>', { desc = 'Shorter window' })
map('n', '<C-Left>', '<cmd>vertical resize -2<CR>', { desc = 'Narrower window' })
map('n', '<C-Right>', '<cmd>vertical resize +2<CR>', { desc = 'Wider window' })
map('n', '<leader>-', '<C-w>s', { desc = 'Split below' })
map('n', '<leader>|', '<C-w>v', { desc = 'Split right' })

-- Buffers
map('n', '<S-h>', '<cmd>bprevious<CR>', { desc = 'Previous buffer' })
map('n', '<S-l>', '<cmd>bnext<CR>', { desc = 'Next buffer' })

-- Editing
map('x', '<', '<gv', { desc = 'Indent left, keep selection' })
map('x', '>', '>gv', { desc = 'Indent right, keep selection' })
map('x', 'J', ":m '>+1<CR>gv=gv", { desc = 'Move selection down', silent = true })
map('x', 'K', ":m '<-2<CR>gv=gv", { desc = 'Move selection up', silent = true })
map('x', 'p', '"_dP', { desc = 'Paste without yanking selection' })
map('n', 'n', 'nzzzv', { desc = 'Next match (centered)' })
map('n', 'N', 'Nzzzv', { desc = 'Previous match (centered)' })

-- Diagnostics ([d / ]d and <C-w>d are built in)
map('n', '<leader>cd', vim.diagnostic.open_float, { desc = 'Line diagnostics' })
map('n', '<leader>xq', vim.diagnostic.setqflist, { desc = 'Diagnostics to quickfix' })

-- Terminal
map('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

-- Toggles (<leader>u...) are in plugins/ui.lua: they show their state in which-key.
