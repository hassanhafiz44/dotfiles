local o = vim.opt

-- UI
o.number = true
o.relativenumber = true
o.cursorline = true
o.signcolumn = 'yes'
o.termguicolors = true
o.showmode = false -- statusline shows it
o.laststatus = 3 -- one global statusline
-- One border style for every float: plugins that leave their border unset
-- (blink.cmp, snacks, mason, gitsigns, LSP hover, diagnostics) follow it.
o.winborder = 'rounded'
o.pumborder = 'rounded' -- native popup menus (wildmenu, built-in completion, mouse menu)
o.list = true
o.listchars = { tab = '» ', trail = '·', nbsp = '␣' }
o.fillchars =
  { eob = ' ', fold = ' ', foldopen = '\u{f078}', foldclose = '\u{f054}', foldsep = ' ' }
o.scrolloff = 8
o.sidescrolloff = 8
o.wrap = false
o.breakindent = true
o.linebreak = true
o.smoothscroll = true
o.pumheight = 12
o.splitright = true
o.splitbelow = true
o.splitkeep = 'screen'
o.confirm = true

-- Editing
o.mouse = 'a'
o.expandtab = true
o.shiftwidth = 2
o.tabstop = 2
o.softtabstop = 2
o.shiftround = true
o.smartindent = true
o.virtualedit = 'block'
o.undofile = true
o.undolevels = 10000
o.swapfile = false
o.updatetime = 250
o.timeoutlen = 300
o.completeopt = { 'menu', 'menuone', 'noselect', 'popup' }
-- kebab-case is one word for w/b/e, ciw, * and completion (also `a-b` in code).
o.iskeyword:append('-')

-- Search
o.ignorecase = true
o.smartcase = true
o.inccommand = 'split'
o.grepprg = 'rg --vimgrep --smart-case'
o.grepformat = '%f:%l:%c:%m'

-- Folding (treesitter, everything open by default)
o.foldmethod = 'expr'
o.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
o.foldtext = ''
o.foldlevel = 99
o.foldlevelstart = 99

-- System clipboard. macOS uses pbcopy. On Linux with no wl-copy/xclip/tmux
-- (e.g. a plain terminal or SSH session), copy through the terminal with OSC 52.
-- Paste returns the last copy instead of asking the terminal: most terminals
-- don't answer OSC 52 reads, so every `p` would hang for 10 s. Paste from other
-- apps with the terminal's own paste key (Ctrl+Shift+V).
if vim.fn.has('mac') == 0 and not (vim.env.WAYLAND_DISPLAY or vim.env.DISPLAY or vim.env.TMUX) then
  local osc52 = require('vim.ui.clipboard.osc52')
  local last = {} ---@type table<string, table>
  local function copy(reg)
    local send = osc52.copy(reg)
    return function(lines, regtype)
      last[reg] = { lines, regtype }
      send(lines)
    end
  end
  local function paste(reg)
    return function() return last[reg] or { {}, 'v' } end
  end
  vim.g.clipboard = {
    name = 'OSC 52 (copy only)',
    copy = { ['+'] = copy('+'), ['*'] = copy('*') },
    paste = { ['+'] = paste('+'), ['*'] = paste('*') },
  }
end
-- Set after startup: querying the provider is slow.
vim.schedule(function() o.clipboard = 'unnamedplus' end)

-- Unused remote-plugin providers (faster startup, quieter :checkhealth)
for _, p in ipairs({ 'node', 'perl', 'python3', 'ruby' }) do
  vim.g['loaded_' .. p .. '_provider'] = 0
end

-- Experimental message + cmdline UI (:help ui2): no "Press ENTER" prompts, the
-- cmdline and messages are floating windows, `g<` / :messages open a pager.
-- Private module, so guard it; it is a no-op when no UI is attached (headless).
pcall(function() require('vim._core.ui2').enable({}) end)
-- `o.cmdheight = 0` looks cleaner (no cmdline row) but hides things like the
-- "recording @q" macro indicator, so cmdheight stays at its default of 1.
