local group = vim.api.nvim_create_augroup('user_config', { clear = true })
local au = function(event, opts)
  opts.group = group
  vim.api.nvim_create_autocmd(event, opts)
end

au({ 'TextYankPost', 'TextPutPost' }, {
  desc = 'Highlight yanked and pasted text',
  callback = function() vim.hl.hl_op({ timeout = 200 }) end,
})

au('BufReadPost', {
  desc = 'Restore last cursor position',
  callback = function(ev)
    if vim.tbl_contains({ 'gitcommit', 'gitrebase' }, vim.bo[ev.buf].filetype) then return end
    local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
    if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(ev.buf) then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

au({ 'FocusGained', 'TermClose', 'TermLeave' }, {
  desc = 'Reload files changed outside nvim',
  command = 'checktime',
})

au('VimResized', {
  desc = 'Equalize splits on resize',
  command = 'tabdo wincmd =',
})

au('FileType', {
  desc = 'Close helper windows with q',
  pattern = { 'help', 'qf', 'man', 'checkhealth', 'lspinfo', 'notify', 'nvim-pack' },
  callback = function(ev)
    vim.bo[ev.buf].buflisted = false
    vim.keymap.set('n', 'q', '<cmd>close<CR>', { buffer = ev.buf, silent = true })
  end,
})

au('FileType', {
  desc = 'Wrap prose (spelling and grammar come from harper-ls, see plugins/lsp.lua)',
  pattern = { 'markdown', 'gitcommit', 'text' },
  callback = function() vim.opt_local.wrap = true end,
})

au('BufWritePre', {
  desc = 'Create missing parent directories on save',
  callback = function(ev)
    if ev.match:match('^%w%w+:[\\/][\\/]') then return end
    vim.fn.mkdir(vim.fn.fnamemodify(vim.uv.fs_realpath(ev.match) or ev.match, ':p:h'), 'p')
  end,
})
