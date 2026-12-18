# Go language server for Neovim (image: nvim-lsp-go).
FROM golang:1.27-trixie
RUN GOBIN=/usr/local/bin go install golang.org/x/tools/gopls@latest \
 && rm -rf /root/go /root/.cache
