# Neovim config

A plain Lua config using [lazy.nvim](https://github.com/folke/lazy.nvim) and the built-in
`vim.lsp.config` / `vim.lsp.enable` API, with no Mason. All language servers have to be
installed on the system and be on `$PATH`.

**Requires Neovim 0.11 or newer** (it uses `vim.lsp.config`, `vim.o.winborder` and the
`main` branch of nvim-treesitter).

## Language servers

The servers enabled in `lua/plugins/lsp.lua`:

| Config name     | Language(s)                | Binary it runs                      | Arch                                                        | NixOS (nixpkgs)                |
|-----------------|----------------------------|-------------------------------------|-------------------------------------------------------------|--------------------------------|
| `luals`         | Lua                        | `lua-language-server`               | `lua-language-server`                                       | `lua-language-server`          |
| `cssls`         | CSS / SCSS / Less          | `vscode-css-language-server`        | `vscode-css-languageserver`                                 | `vscode-langservers-extracted` |
| `jsonls`        | JSON / JSONC               | `vscode-json-language-server`       | `vscode-json-languageserver`                                | `vscode-langservers-extracted` |
| `htmlls`        | HTML                       | `vscode-html-language-server`       | `vscode-html-languageserver`                                | `vscode-langservers-extracted` |
| `phpls`         | PHP                        | `intelephense`                      | AUR `nodejs-intelephense` (or `npm i -g intelephense`)      | `intelephense` *(unfree)*      |
| `ts_ls`         | JS / TS / JSX / TSX        | `typescript-language-server`        | `typescript-language-server` + `typescript`                 | `typescript-language-server`   |
| `zls`           | Zig                        | `zls`                               | `zls`                                                       | `zls`                          |
| `nil_ls`        | Nix                        | `nil` (+ `alejandra` to format)     | AUR `nil`, AUR `alejandra` (or `cargo install`)             | `nil`, `alejandra`             |
| `rust_analyzer` | Rust                       | `rust-analyzer` (+ `rustfmt`)       | `rust-analyzer`, `rust` (ships `rustfmt`), or via `rustup`  | `rust-analyzer`, `rustfmt`     |
| `clangd`        | C / C++ / ObjC             | `clangd`                            | `clang`                                                     | `clang-tools`                  |
| `serve_d`       | D                          | `serve-d`                           | AUR `serve-d`                                               | `serve-d`                      |
| `hls`           | Haskell                    | `haskell-language-server-wrapper` (+ `fourmolu`) | `ghcup install hls` (recommended) or `haskell-language-server`; `fourmolu` via ghcup/cabal | `haskell-language-server`, `fourmolu` |
| `gopls`         | Go                         | `gopls`                             | `gopls` (+ `go`)                                            | `gopls` (+ `go`)               |
| `templ`         | templ                      | `templ lsp`                         | AUR `templ-bin` (or `go install github.com/a-h/templ/cmd/templ@latest`) | `templ`                        |
| `c3lsp` *(off)* | C3                         | `c3-lsp`                            | AUR `c3-lsp` / build from source                            | build from source              |

`c3lsp` is commented out in `vim.lsp.enable`. Uncomment it once `c3-lsp` is installed.

AUR package names change from time to time. If one of the AUR names above doesn't resolve,
search with `yay -Ss <name>` or `paru -Ss <name>`.

## Other tools the plugins need

| Needed for                                   | Arch                         | NixOS                        |
|----------------------------------------------|------------------------------|------------------------------|
| lazy.nvim bootstrap, fugitive                | `git`                        | `git`                        |
| nvim-treesitter (compiles parsers)           | `gcc`, `make`, `tree-sitter-cli` | `gcc`, `gnumake`, `tree-sitter` |
| Telescope `live_grep` / `find_files`         | `ripgrep`, `fd`              | `ripgrep`, `fd`              |
| System clipboard (`clipboard=unnamedplus`)   | `xclip` (X11) or `wl-clipboard` (Wayland) | `xclip` or `wl-clipboard` |
| Node-based servers (ts, html/css/json, php)  | `nodejs`, `npm`              | `nodejs`                     |
| Icons (lualine, nvim-tree, devicons)         | any Nerd Font, e.g. `ttf-jetbrains-mono-nerd` | `nerd-fonts.jetbrains-mono` |

## Copy-paste install

### Arch

```sh
# official repos
sudo pacman -S --needed neovim git gcc make tree-sitter-cli ripgrep fd xclip nodejs npm \
  ttf-jetbrains-mono-nerd \
  lua-language-server vscode-css-languageserver vscode-json-languageserver \
  vscode-html-languageserver typescript-language-server typescript \
  zls rust-analyzer rust clang gopls go

# AUR (yay or paru)
yay -S --needed nodejs-intelephense nil alejandra serve-d templ-bin

# Haskell (ghcup is the usual way to get a matching GHC + HLS + fourmolu)
ghcup install hls
cabal install fourmolu
```

### NixOS (home-manager `home.packages` or `environment.systemPackages`)

```nix
# intelephense is unfree: needs nixpkgs.config.allowUnfree = true;
with pkgs; [
  neovim
  # language servers
  lua-language-server
  vscode-langservers-extracted # css, html, json (also eslint)
  intelephense
  typescript-language-server
  zls
  nil
  alejandra
  rust-analyzer
  rustfmt
  clang-tools # clangd
  serve-d
  haskell-language-server
  fourmolu
  gopls
  templ
  # plugin dependencies
  git
  gcc
  gnumake
  tree-sitter
  ripgrep
  fd
  xclip
  nodejs
  nerd-fonts.jetbrains-mono # put this in fonts.packages on NixOS
]
```

## Notes

- **clangd on NixOS**: NixOS has no `/usr/include`, so `lsp.lua` asks `gcc` for its include
  paths and passes them to clangd as fallback flags. It also adds `/run/current-system/sw/include`
  and sets `--query-driver` to `/nix/store/...` globs. On Arch these extra paths don't exist and
  do nothing, so you can leave them in.
- **Format on save** runs for every server that supports formatting, except PHP, C and C++.
  Press `<F3>` to format by hand.
- **nil**: flake auto-eval is turned off on purpose, because it makes `nil` evaluate all of nixpkgs.
