# ~/.config

macOS dotfiles managed from `~/.config` with a whitelist `.gitignore` and bootstrapped via `make` (`bin/dabootstrap`).

## Setup

```sh
cp .damachine.example .damachine   # optional per-machine overrides (theGrid dev mode, SSH hosts)
brew bundle                        # install Brewfile packages
make                               # run full dabootstrap setup (symlinks, services, theGrid, claude, herdr, lsp)
```

Run `make help` for individual targets (`symlinks`, `services`, `thegrid`, `claude`, `herdr`, `lsp`, `terminfo`, `status`, `cleanup`).

## Layout

- **`.damachine` / `.damachine.example`** — untracked per-machine bootstrap config (`THEGRID_DEV`, `THEGRID_REPO`, `SSH_HOSTS`)
- **`Brewfile`** — Homebrew taps, formulas, and casks
- **`bin/`** — utility and bootstrap scripts symlinked into `~/.local/bin` (including `dabootstrap`)
- **`thegrid/`** — theGrid macOS window manager config (`config.yaml`, `bfd.yaml`, `herdr-nav.sh`)
- **`herdr-app/`** — customized Herdr desktop app keys, settings, layouts, themes, and local mods
- **`ghostty/`** — Ghostty terminal configuration
- **`nvim/`** — Neovim (`0.11+`) Lua configuration (`lazy.nvim`, LSP, treesitter, conform)
- **`zsh/`** — Zsh config (`zsh/.zshrc`, oh-my-zsh + powerlevel10k; loads `~/.zshrc.local` last)
- **`claude/`** — shared Claude Code settings (`settings.shared.json`), statusline, keybindings, output styles, and theme wrapper
- **`agy/`** — Antigravity CLI config and statusline (`agy/statusline.sh`)
