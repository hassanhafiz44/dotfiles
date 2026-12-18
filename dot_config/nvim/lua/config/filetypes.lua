-- Filetypes Neovim doesn't detect on its own. The "yaml.docker-compose" form is
-- what docker-language-server / yamlls expect; treesitter still uses yaml.
-- Matches compose.yaml, compose.production.yaml, docker-compose.override.yml, ...
vim.filetype.add({
  pattern = {
    ['.*/compose%.ya?ml'] = 'yaml.docker-compose',
    ['.*/compose%.[%w%-_]+%.ya?ml'] = 'yaml.docker-compose',
    ['.*/docker%-compose%.ya?ml'] = 'yaml.docker-compose',
    ['.*/docker%-compose%.[%w%-_]+%.ya?ml'] = 'yaml.docker-compose',
  },
  filename = { ['docker-bake.hcl'] = 'hcl.docker-bake' },
})
