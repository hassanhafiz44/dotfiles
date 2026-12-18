-- nvim-treesitter (main branch) only installs parsers; highlighting, folds and
-- indent are switched on per buffer below. Building parsers needs the
-- tree-sitter CLI (installed by Mason) and a C compiler.
local ts = require('nvim-treesitter')

local ensure = {
  'bash',
  'c',
  'css',
  'diff',
  'dockerfile',
  'git_config',
  'git_rebase',
  'gitcommit',
  'gitignore',
  'go',
  'html',
  'javascript',
  'jsdoc',
  'json',
  'lua',
  'luadoc',
  'markdown',
  'markdown_inline',
  'php',
  'python',
  'query',
  'regex',
  'rust',
  'scss',
  'sql',
  'toml',
  'tsx',
  'typescript',
  'vim',
  'vimdoc',
  'yaml',
  'zsh',
}

local function ts_ready() return vim.fn.executable('tree-sitter') == 1 end

local function install_missing()
  local installed = ts.get_installed()
  local missing = vim.tbl_filter(function(l) return not vim.tbl_contains(installed, l) end, ensure)
  if #missing > 0 then ts.install(missing) end
end

if ts_ready() then
  install_missing()
else
  -- First start: wait for Mason to finish installing the tree-sitter CLI.
  require('mason-registry'):on('package:install:success', function(pkg)
    if pkg.name == 'tree-sitter-cli' then vim.schedule(install_missing) end
  end)
end

local function attach(buf, lang)
  if not pcall(vim.treesitter.start, buf, lang) then return false end
  vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  return true
end

vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('user_treesitter', { clear = true }),
  callback = function(ev)
    local lang = vim.treesitter.language.get_lang(ev.match)
    if not lang or attach(ev.buf, lang) then return end
    -- No parser yet: install it on demand if nvim-treesitter knows the language.
    if ts_ready() and vim.tbl_contains(ts.get_available(), lang) then
      ts.install({ lang }):await(function()
        vim.schedule(function()
          if vim.api.nvim_buf_is_valid(ev.buf) then attach(ev.buf, lang) end
        end)
      end)
    end
  end,
})
