-- Mason installs LSP servers and tools into stdpath('data')/mason and puts its
-- bin/ on PATH. Things that need a missing toolchain (npm, go, cargo, php) are
-- only installed when that toolchain exists, so the config works on any machine.
require('mason').setup()

local has = function(bin) return vim.fn.executable(bin) == 1 end

-- Non-LSP tools (LSP servers are listed in plugins/lsp.lua)
local tools = { 'tree-sitter-cli', 'stylua', 'shfmt', 'yamlfmt' }
if has('npm') then vim.list_extend(tools, { 'prettierd', 'shellcheck' }) end -- shellcheck: bashls (Docker has its own)
if has('go') then vim.list_extend(tools, { 'goimports' }) end

local registry = require('mason-registry')
registry.refresh(function()
  for _, name in ipairs(tools) do
    local ok, pkg = pcall(registry.get_package, name)
    if ok and not pkg:is_installed() and not pkg:is_installing() then
      vim.notify('Mason: installing ' .. name)
      pkg:install()
    end
  end
end)
