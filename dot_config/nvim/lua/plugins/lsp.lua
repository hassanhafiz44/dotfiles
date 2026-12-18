-- Server configs come from nvim-lspconfig (lsp/*.lua) and are enabled by
-- mason-lspconfig for every server Mason has installed. Per-server overrides go
-- through vim.lsp.config(). Add servers with :Mason or the list below.
local has = function(bin) return vim.fn.executable(bin) == 1 end

-- Servers that ship as a prebuilt binary or a pip package need no toolchain:
-- basedpyright (pypi, bundles its own node), ruff, docker-language-server
-- (Dockerfile / Compose) and harper-ls (grammar, see below).
local servers =
  { 'lua_ls', 'taplo', 'marksman', 'basedpyright', 'ruff', 'docker_language_server', 'harper_ls' }
if has('npm') then
  vim.list_extend(servers, {
    'ts_ls',
    'eslint',
    'tailwindcss',
    'html',
    'cssls',
    'jsonls',
    'yamlls',
    'bashls',
    'intelephense',
  })
end
if has('go') then table.insert(servers, 'gopls') end
if has('cargo') then table.insert(servers, 'rust_analyzer') end

-- Languages whose toolchain isn't installed here run their servers in Docker
-- instead (plugins/docker_lsp.lua): go, node (TypeScript/ESLint/Tailwind/PHP,
-- HTML/CSS/JSON/YAML/Bash), rust.
local docker_langs = {}
if has('docker') then
  for lang, bin in pairs({ go = 'go', node = 'npm', rust = 'cargo' }) do
    if not has(bin) then table.insert(docker_langs, lang) end
  end
end

vim.lsp.config('*', { capabilities = require('blink.cmp').get_lsp_capabilities() })

-- Leave JS/TS formatting to prettier (conform) or ESLint's fixes, so files
-- aren't reformatted in a style the project doesn't use.
vim.lsp.config('ts_ls', {
  on_init = function(client)
    client.server_capabilities.documentFormattingProvider = false
    client.server_capabilities.documentRangeFormattingProvider = false
  end,
})

-- Only where Tailwind classes are written (not markdown, etc.).
vim.lsp.config('tailwindcss', {
  filetypes = {
    'html',
    'css',
    'scss',
    'postcss',
    'javascript',
    'javascriptreact',
    'typescript',
    'typescriptreact',
    'vue',
    'svelte',
    'astro',
    'php',
    'blade',
  },
})

vim.lsp.config('lua_ls', {
  settings = {
    Lua = {
      completion = { callSnippet = 'Replace' },
      hint = { enable = true },
      diagnostics = { disable = { 'missing-fields' } },
    },
  },
})

-- Python: basedpyright for types, ruff for lint + imports. Formatting is ruff's
-- (conform); ruff's hover would duplicate basedpyright's.
vim.lsp.config('basedpyright', {
  settings = { basedpyright = { analysis = { typeCheckingMode = 'standard' } } },
})
vim.lsp.config('ruff', {
  on_attach = function(client) client.server_capabilities.hoverProvider = false end,
})

-- JSON / YAML schemas (package.json, tsconfig, GitHub/Forgejo workflows,
-- compose files, ...) from the SchemaStore catalog. The catalog is large, so
-- it's loaded when the server starts, not at Neovim startup.
vim.lsp.config('jsonls', {
  settings = { json = { validate = { enable = true } } },
  before_init = function(_, config)
    config.settings.json.schemas = require('schemastore').json.schemas()
  end,
})
vim.lsp.config('yamlls', {
  settings = {
    yaml = { schemaStore = { enable = false, url = '' } }, -- SchemaStore.nvim replaces the built-in one
  },
  before_init = function(_, config)
    config.settings.yaml.schemas = require('schemastore').yaml.schemas()
  end,
})

-- Docker's server phones home unless told otherwise.
vim.lsp.config('docker_language_server', { init_options = { telemetry = 'off' } })

-- Grammar and spelling for prose and code comments (the built-in 'spell' is
-- off; <leader>us turns it on). Words added with <leader>cw or a code action
-- land in spell/harper.txt, which lives in this config.
-- Harper only understands the language ids it knows: "shellscript", not "sh" or "zsh".
local english_dialect = 'American' -- American | British | Australian | Canadian | Indian
vim.lsp.config('harper_ls', {
  -- Prose first, then languages whose comments are worth checking.
  filetypes = vim.split(
    'markdown gitcommit text lua python sh bash zsh go rust php c toml html'
      .. ' javascript javascriptreact typescript typescriptreact',
    ' '
  ),
  get_language_id = function(_, ft)
    return (ft == 'sh' or ft == 'bash' or ft == 'zsh') and 'shellscript' or ft
  end,
  settings = {
    ['harper-ls'] = {
      dialect = english_dialect,
      userDictPath = vim.fn.stdpath('config') .. '/spell/harper.txt',
      diagnosticSeverity = 'hint',
      markdown = { IgnoreLinkTitle = true },
      linters = { -- style rules that are mostly noise in code comments and notes
        SentenceCapitalization = false, -- lowercase comments and table cells
        SplitWords = false, -- identifiers like "statusline" in comments
        UseTitleCase = false, -- sentence-case headings are fine
        OrthographicConsistency = false,
        ExpandConfiguration = false,
        OxfordComma = false,
        CompoundNouns = false,
        LongSentences = false,
      },
    },
  },
})

require('mason-lspconfig').setup({
  ensure_installed = servers,
  automatic_enable = { exclude = { 'stylua' } }, -- stylua runs via conform
})

vim.diagnostic.config({
  severity_sort = true,
  underline = true,
  update_in_insert = false,
  virtual_text = { spacing = 2, source = 'if_many' },
  float = { source = 'if_many', title = 'Diagnostics', header = '' }, -- border: 'winborder'
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = '\u{f057} ',
      [vim.diagnostic.severity.WARN] = '\u{f071} ',
      [vim.diagnostic.severity.INFO] = '\u{f05a} ',
      [vim.diagnostic.severity.HINT] = '\u{f0335} ',
    },
  },
})

-- Built-in LSP maps (nvim 0.11+): K hover, grn rename, gra code action,
-- gO document symbols. grr/gri/grt are replaced below with picker versions.
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('user_lsp', { clear = true }),
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    local map = function(keys, fn, desc, mode)
      vim.keymap.set(mode or 'n', keys, fn, { buffer = ev.buf, desc = desc })
    end
    local P = function(name)
      return function() Snacks.picker[name]() end
    end

    map('gd', P('lsp_definitions'), 'Go to definition')
    map('gD', vim.lsp.buf.declaration, 'Go to declaration')
    map('grr', P('lsp_references'), 'References')
    map('gri', P('lsp_implementations'), 'Implementations')
    map('grt', P('lsp_type_definitions'), 'Type definition')
    map('<leader>ss', P('lsp_symbols'), 'Document symbols')
    map('<leader>sS', P('lsp_workspace_symbols'), 'Workspace symbols')
    -- Buffer-local so filetype plugins (e.g. Python's [[ / ]]) don't shadow them.
    if client and client:supports_method('textDocument/documentHighlight', ev.buf) then
      map(']]', function() Snacks.words.jump(vim.v.count1) end, 'Next reference')
      map('[[', function() Snacks.words.jump(-vim.v.count1) end, 'Previous reference')
    end
    map('<leader>ca', vim.lsp.buf.code_action, 'Code action', { 'n', 'x' })
    map('<leader>cr', vim.lsp.buf.rename, 'Rename')
    map('<leader>cl', '<cmd>checkhealth vim.lsp<CR>', 'LSP info')

    if client and client.name == 'harper_ls' then
      -- Underline only: no end-of-line text or signs for grammar hints.
      vim.diagnostic.config(
        { virtual_text = false, signs = false },
        vim.lsp.diagnostic.get_namespace(client.id)
      )
      map('<leader>cw', function()
        vim.lsp.buf.code_action({
          apply = true,
          filter = function(action) return action.title:find('user dictionary', 1, true) ~= nil end,
        })
      end, 'Add word to dictionary')
    end

    if client and client:supports_method('textDocument/inlayHint', ev.buf) then
      vim.lsp.inlay_hint.enable(true, { bufnr = ev.buf })
    end
  end,
})

if #docker_langs > 0 then require('plugins.docker_lsp').setup(docker_langs) end
