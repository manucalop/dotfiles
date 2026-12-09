command -v mise >/dev/null || return 0
eval "$(mise activate "${ZSH_VERSION:+zsh}${BASH_VERSION:+bash}")"
