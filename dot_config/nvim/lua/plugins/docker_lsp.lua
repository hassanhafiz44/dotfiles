-- Language servers in Docker, for machines that keep toolchains in containers
-- only. A language is handled here when its host tool (go / npm / cargo) is
-- missing and docker exists; see plugins/lsp.lua. Each language has an image
-- built from docker/<lang>/Dockerfile, built automatically the first time a
-- file of that language is opened. :DockerLspBuild [lang] updates images.
local M = {}

local dir = vim.fn.stdpath('config') .. '/docker'
-- Must match the cache location in docker/lsp.
local cache = (vim.env.XDG_CACHE_HOME or vim.env.HOME .. '/.cache') .. '/nvim-docker/'

M.langs = {
  go = {
    servers = { gopls = { 'gopls' } },
    image_paths = { '/usr/local/go/' }, -- GOROOT (standard library sources)
  },
  node = {
    servers = {
      ts_ls = { 'typescript-language-server', '--stdio' },
      eslint = { 'vscode-eslint-language-server', '--stdio' },
      tailwindcss = { 'tailwindcss-language-server', '--stdio' },
      intelephense = { 'intelephense', '--stdio' },
      html = { 'vscode-html-language-server', '--stdio' },
      cssls = { 'vscode-css-language-server', '--stdio' },
      jsonls = { 'vscode-json-language-server', '--stdio' },
      yamlls = { 'yaml-language-server', '--stdio' },
      bashls = { 'bash-language-server', 'start' },
    },
    image_paths = { '/usr/local/lib/node_modules/' }, -- global typescript libs, PHP stubs
    config = {
      -- Use the image's TypeScript when the project has no node_modules/typescript.
      ts_ls = {
        init_options = {
          tsserver = { fallbackPath = '/usr/local/lib/node_modules/typescript/lib' },
        },
      },
    },
  },
  rust = {
    servers = { rust_analyzer = { 'rust-analyzer' } },
    image_paths = { '/usr/local/rustup/' }, -- std sources (rust-src)
  },
}

local function image(lang) return 'nvim-lsp-' .. lang end

-- Is this a dependency or toolchain file (not part of a project)?
local function is_library(lang, fname)
  if vim.startswith(fname, cache .. lang .. '/') then return true end
  for _, p in ipairs(M.langs[lang].image_paths) do
    if vim.startswith(fname, p) then return true end
  end
  return false
end

-- Library files attach to the server already running for the project the
-- user jumped from, instead of starting a new one.
local function reuse_client(name, lang, fname, on_dir)
  if not is_library(lang, fname) then return false end
  local clients = vim.lsp.get_clients({ name = name })
  if #clients > 0 then on_dir(clients[#clients].config.root_dir) end
  return true
end

-- Root detection that doesn't shell out to host tools (lspconfig's defaults
-- for these run `go env` / `cargo metadata`).
local custom_root = {
  gopls = function(fname)
    return vim.fs.root(fname, 'go.work') or vim.fs.root(fname, { 'go.mod', '.git' })
  end,
  rust_analyzer = function(fname)
    -- Cargo.lock sits at the workspace root, also for workspace members.
    return vim.fs.root(fname, 'Cargo.lock')
      or vim.fs.root(fname, { 'Cargo.toml', 'rust-project.json' })
      or vim.fs.root(fname, '.git')
  end,
}

-- Roots that would mount too much ("/", $HOME, or lspconfig's fallback to the
-- current directory) are replaced by the file's own folder, mounted read-only.
local readonly_roots = {}
local function safe_root(root, fname)
  local home = vim.uv.os_homedir()
  local inside = root and (fname == root or vim.startswith(fname, root .. '/'))
  if inside and root ~= '/' and root ~= home then
    readonly_roots[root] = nil
    return root
  end
  local d = vim.fs.dirname(fname)
  if not d or d == '/' then return nil end
  readonly_roots[d] = true
  return d
end

local function configure(lang)
  for name, cmd in pairs(M.langs[lang].servers) do
    local default_root = vim.lsp.config[name] and vim.lsp.config[name].root_dir
    local default_before_init = vim.lsp.config[name] and vim.lsp.config[name].before_init
    vim.lsp.config(name, (M.langs[lang].config or {})[name] or {})
    vim.lsp.config(name, {
      -- Servers exit when the editor PID they're given isn't running, and
      -- Neovim's PID doesn't exist inside the container. A null PID turns that
      -- check off; the container still exits when Neovim closes the pipe.
      before_init = function(params, config)
        params.processId = vim.NIL
        if default_before_init then default_before_init(params, config) end
      end,
      cmd = function(dispatchers, config)
        local root = config.root_dir
        local ro = readonly_roots[root] and '1' or '0'
        return vim.lsp.rpc.start(
          vim.list_extend({ dir .. '/lsp', lang, root }, cmd),
          dispatchers,
          { env = { NVIM_LSP_READONLY = ro } }
        )
      end,
      root_dir = function(bufnr, on_dir)
        local fname = vim.api.nvim_buf_get_name(bufnr)
        if fname == '' then return end -- unnamed buffer: nothing to mount
        if reuse_client(name, lang, fname, on_dir) then return end
        local function done(root)
          root = safe_root(root, fname)
          if root then on_dir(root) end
        end
        if custom_root[name] then
          done(custom_root[name](fname))
        elseif type(default_root) == 'function' then
          -- Defaults that decline (e.g. eslint without a config) never call back.
          default_root(bufnr, done)
        else
          done(vim.fs.root(fname, vim.lsp.config[name].root_markers or { '.git' }))
        end
      end,
    })
  end
end

local state = {} -- lang -> 'checking' | 'building' | 'ready' | 'failed'

local function build(lang, opts, on_done)
  state[lang] = 'building'
  vim.notify(
    ('Building Docker image %s%s...'):format(
      image(lang),
      opts.first and ' (first time takes a few minutes)' or ''
    )
  )
  local args = { 'docker', 'build', '--pull', '-t', image(lang), dir .. '/' .. lang }
  if opts.no_cache then table.insert(args, 3, '--no-cache') end
  vim.system(
    args,
    { text = true },
    vim.schedule_wrap(function(res)
      if res.code ~= 0 then
        state[lang] = 'failed'
        local err = vim.list_slice(vim.split(res.stderr or '', '\n'), 1, 15)
        vim.notify(
          ('Building %s failed:\n%s'):format(image(lang), table.concat(err, '\n')),
          vim.log.levels.ERROR
        )
        return
      end
      state[lang] = 'ready'
      vim.notify(image(lang) .. ' image ready')
      if on_done then on_done() end
    end)
  )
end

local function enable(lang) vim.lsp.enable(vim.tbl_keys(M.langs[lang].servers)) end

-- First file of a language: enable its servers, building the image if needed.
local function activate(lang)
  if state[lang] then return end
  state[lang] = 'checking'
  if vim.system({ 'docker', 'image', 'inspect', image(lang) }):wait().code == 0 then
    state[lang] = 'ready'
    enable(lang)
  else
    build(lang, { first = true }, function() enable(lang) end)
  end
end

-- Read a file that only exists inside the image (go-to-definition into a
-- standard library). The buffer is read-only.
local function read_from_image(lang, ev)
  local res = vim
    .system({ 'docker', 'run', '--rm', image(lang), 'cat', ev.match }, { text = true })
    :wait()
  local lines = vim.split(res.code == 0 and res.stdout or res.stderr, '\n')
  if lines[#lines] == '' then table.remove(lines) end
  vim.api.nvim_buf_set_lines(ev.buf, 0, -1, false, lines)
  vim.bo[ev.buf].modified = false
  vim.bo[ev.buf].readonly = true
  vim.bo[ev.buf].modifiable = false
  vim.api.nvim_exec_autocmds('BufReadPost', { buffer = ev.buf, modeline = false })
end

function M.setup(langs)
  local group = vim.api.nvim_create_augroup('user_docker_lsp', { clear = true })

  for _, lang in ipairs(langs) do
    configure(lang)

    local filetypes = {}
    for name in pairs(M.langs[lang].servers) do
      vim.list_extend(filetypes, vim.lsp.config[name].filetypes or {})
    end
    vim.api.nvim_create_autocmd('FileType', {
      group = group,
      pattern = vim.fn.uniq(vim.fn.sort(filetypes)),
      callback = function() activate(lang) end,
    })

    for _, p in ipairs(M.langs[lang].image_paths) do
      if not vim.uv.fs_stat(p) then
        vim.api.nvim_create_autocmd('BufReadCmd', {
          group = group,
          pattern = p .. '*',
          callback = function(ev) read_from_image(lang, ev) end,
        })
      end
    end
  end

  -- goimports isn't available, so organize imports through gopls on save
  -- (conform then formats with gopls as the fallback formatter).
  if vim.tbl_contains(langs, 'go') then
    vim.api.nvim_create_autocmd('BufWritePre', {
      group = group,
      pattern = '*.go',
      callback = function(ev)
        local client = vim.lsp.get_clients({ bufnr = ev.buf, name = 'gopls' })[1]
        if not client then return end
        local params = vim.lsp.util.make_range_params(0, client.offset_encoding)
        params.context = { only = { 'source.organizeImports' }, diagnostics = {} }
        local res = client:request_sync('textDocument/codeAction', params, 2000, ev.buf)
        for _, action in ipairs(res and res.result or {}) do
          if action.edit then
            vim.lsp.util.apply_workspace_edit(action.edit, client.offset_encoding)
          end
        end
      end,
    })
  end

  vim.api.nvim_create_user_command('DockerLspBuild', function(cmd)
    local targets = cmd.args ~= '' and { cmd.args } or langs
    for _, lang in ipairs(targets) do
      build(
        lang,
        { no_cache = true },
        function() vim.notify(image(lang) .. ' updated. Restart Neovim (:restart) to use it.') end
      )
    end
  end, {
    nargs = '?',
    complete = function() return langs end,
    desc = 'Rebuild Docker language-server images (updates servers and toolchains)',
  })
end

return M
