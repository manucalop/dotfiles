command -v thefuck >/dev/null || return 0
eval "$(thefuck --alias)"
