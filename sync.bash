#!/bin/bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

function detect_platform {
    if [[ "$(uname)" == "Darwin" ]]; then
        echo macos
    elif [[ -d /usr/share/omarchy ]]; then
        echo omarchy
    else
        echo "Unsupported platform" >&2
        exit 1
    fi
}

function backup_conflicts {
    local pkg rel src target
    for pkg in "$@"; do
        while IFS= read -r -d '' src; do
            rel="${src#"$DOTFILES_DIR/$pkg/"}"
            [[ "$(basename "$rel")" == .gitignore ]] && continue
            target="$HOME/$rel"
            [[ -e "$target" || -L "$target" ]] || continue
            [[ "$(readlink -f "$target")" == "$(readlink -f "$src")" ]] && continue
            [[ -L "$target" && "$(readlink "$target")" == *dotfiles/* ]] && continue
            echo "Backing up ~/$rel"
            mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
            mv "$target" "$BACKUP_DIR/$rel"
        done < <(find "$DOTFILES_DIR/$pkg" \( -type f -o -type l \) -print0)
    done
}

function prune_old_links {
    local link
    while IFS= read -r -d '' link; do
        [[ "$(readlink "$link")" == *dotfiles/home/* && ! -e "$link" ]] || continue
        echo "Removing stale link $link"
        rm "$link"
    done < <(find "$HOME" -maxdepth 4 -type l -print0 2>/dev/null)
}

function link_dotfiles {
    echo "Linking: $*"
    cd "$DOTFILES_DIR"
    prune_old_links
    backup_conflicts "$@"
    stow --no-folding --restow -t "$HOME" "$@"
}

function setup_macos {
    if ! command -v brew &>/dev/null; then
        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    fi
    command -v stow &>/dev/null || brew install stow
    if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
        sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
    fi
    link_dotfiles common macos
    local tap
    for tap in felixkratz/formulae libsql/sqld mediosz/tap nikitabobko/tap; do
        brew trust "$tap" 2>/dev/null || true
    done
    brew bundle --file="$DOTFILES_DIR/packages/Brewfile"
    mise install
}

function hook_bashrc {
    local line='[ -f ~/.bash_aliases ] && . ~/.bash_aliases'
    grep -qxF "$line" "$HOME/.bashrc" || printf '\n%s\n' "$line" >>"$HOME/.bashrc"
}

function adopt_omarchy_configs {
    local shipped="${OMARCHY_PATH:-/usr/share/omarchy}/config" rel dest
    local -a roots
    mapfile -t roots < <(ls -A "$shipped")
    while IFS= read -r -d '' rel; do
        case "$rel" in
            *.bak.* | *.sample | *.lock | fcitx5/* | chromium/Default/* | */com.anthropic.*) continue ;;
        esac
        dest="$DOTFILES_DIR/omarchy/.config/$rel"
        [[ -e "$dest" ]] && continue
        echo "Adopting ~/.config/$rel"
        mkdir -p "$(dirname "$dest")"
        cp -p "$HOME/.config/$rel" "$dest"
    done < <(cd "$HOME/.config" && find "${roots[@]}" -type f -print0 2>/dev/null)
}

function install_system_files {
    local src rel changed=0
    while IFS= read -r -d '' src; do
        rel="${src#"$DOTFILES_DIR/system/omarchy"}"
        cmp -s "$src" "$rel" && continue
        echo "Installing $rel"
        sudo install -Dm644 "$src" "$rel"
        changed=1
    done < <(find "$DOTFILES_DIR/system/omarchy" -type f -print0)
    systemctl is-enabled -q keyd || sudo systemctl enable --now keyd
    if (( changed )); then
        sudo keyd reload
    fi
}

function setup_omarchy {
    mapfile -t packages < <(grep -vE '^\s*(#|$)' "$DOTFILES_DIR/packages/arch.txt")
    omarchy pkg add "${packages[@]}"
    omarchy pkg present github-cli || omarchy-pkg-add-curated github-cli
    adopt_omarchy_configs
    link_dotfiles common omarchy
    install_system_files
    hook_bashrc
    rustup default stable
    mise install
    uv tool install nox
}

case "$(detect_platform)" in
    macos) setup_macos ;;
    omarchy) setup_omarchy ;;
esac

if [[ -d "$BACKUP_DIR" ]]; then
    echo "Replaced files saved in $BACKUP_DIR"
fi
