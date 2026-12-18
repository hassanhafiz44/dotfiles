require('gitsigns').setup({
  on_attach = function(buf)
    local gs = require('gitsigns')
    local map = function(mode, keys, fn, desc)
      vim.keymap.set(mode, keys, fn, { buffer = buf, desc = desc })
    end

    map('n', ']h', function()
      if vim.wo.diff then
        vim.cmd.normal({ ']c', bang = true })
      else
        gs.nav_hunk('next')
      end
    end, 'Next hunk')
    map('n', '[h', function()
      if vim.wo.diff then
        vim.cmd.normal({ '[c', bang = true })
      else
        gs.nav_hunk('prev')
      end
    end, 'Previous hunk')

    map('n', '<leader>hs', gs.stage_hunk, 'Stage hunk')
    map('n', '<leader>hr', gs.reset_hunk, 'Reset hunk')
    map(
      'x',
      '<leader>hs',
      function() gs.stage_hunk({ vim.fn.line('.'), vim.fn.line('v') }) end,
      'Stage selection'
    )
    map(
      'x',
      '<leader>hr',
      function() gs.reset_hunk({ vim.fn.line('.'), vim.fn.line('v') }) end,
      'Reset selection'
    )
    map('n', '<leader>hS', gs.stage_buffer, 'Stage buffer')
    map('n', '<leader>hR', gs.reset_buffer, 'Reset buffer')
    map('n', '<leader>hp', gs.preview_hunk_inline, 'Preview hunk')
    map('n', '<leader>hb', function() gs.blame_line({ full = true }) end, 'Blame line')
    map('n', '<leader>hB', gs.blame, 'Blame buffer')
    map('n', '<leader>hd', gs.diffthis, 'Diff against index')
    map({ 'o', 'x' }, 'ih', gs.select_hunk, 'Hunk')
  end,
})
