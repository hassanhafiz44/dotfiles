# TypeScript/JavaScript, ESLint, Tailwind CSS, PHP, HTML, CSS, JSON, YAML and Bash
# language servers for Neovim (image: nvim-lsp-node). Projects' own node_modules
# are preferred by the servers when present (typescript, eslint, tailwindcss).
# typescript is pinned to 5: 7.x is the native rewrite without tsserver, which
# typescript-language-server needs. Your projects use ^5 too.
FROM node:24-trixie-slim
# bash-language-server runs shellcheck when it finds it on PATH.
RUN apt-get update \
 && apt-get install -y --no-install-recommends shellcheck \
 && rm -rf /var/lib/apt/lists/*
RUN npm install -g \
      typescript@5 \
      typescript-language-server \
      vscode-langservers-extracted \
      @tailwindcss/language-server \
      intelephense \
      bash-language-server \
      yaml-language-server \
 && npm cache clean --force
