# Setup

```bash
git clone https://github.com/manucalop/dotfiles.git ~/dotfiles
bash ~/dotfiles/sync.bash
```

`sync.bash` is idempotent; rerun it to sync. It detects the platform, installs
packages, and stows the matching packages into `~` (`stow --no-folding`).
Conflicting files are moved to `~/.dotfiles-backup/<timestamp>/` first.

## Layout

| Dir | Stowed on | Contents |
|---|---|---|
| `common/` | all | bash libs, nvim, tmux, git, mise, Claude Code, agents |
| `macos/` | macOS | zsh, aerospace, borders, karabiner, wezterm, ghostty, brew-only libs |
| `omarchy/` | Omarchy | only Omarchy configs you changed (hypr, shell, foot, tmux) |
| `legacy/` | never | old X11/i3/Debian setup, kept for reference |
| `system/omarchy/` | Omarchy (copied to `/`) | root-owned files, e.g. keyd: Caps = Esc on tap, Ctrl on hold |
| `packages/` | — | `Brewfile` (macOS), `arch.txt` (Omarchy) |

Language toolchains (go, bun, pnpm) come from `common/.config/mise/config.toml`.

## Omarchy notes

- `~/.bashrc` stays Omarchy's; sync appends a line sourcing `~/.bash_aliases`.
- Track an Omarchy config only once you change it: move it into `omarchy/.config/` and rerun sync.
- Omarchy's `~/.config/tmux/tmux.conf` ends by sourcing `~/.tmux.conf` (common), so yours wins.
- `omarchy refresh` writes through the symlinks; review changes with `git diff`.
