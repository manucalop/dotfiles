command -v direnv >/dev/null || return 0
eval "$(direnv hook "${ZSH_VERSION:+zsh}${BASH_VERSION:+bash}")"
