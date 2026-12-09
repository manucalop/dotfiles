for dir in "$HOME/.local/bin" "$HOME/.bashrc.d/bin"; do
    case ":$PATH:" in *":$dir:"*) ;; *) [ -d "$dir" ] && PATH="$dir:$PATH" ;; esac
done
unset dir
export PATH
