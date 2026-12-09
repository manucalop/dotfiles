function show_info() {
    local branch=$(git rev-parse --abbrev-ref HEAD 2> /dev/null)
    local cwd=$(echo $PWD | sed -E 's/.*\/(.*)\/(.*)\/(.*)/\1\/\2\/\3/')

    if [[ -n $branch ]]; then
        echo " $branch"
    fi
    echo " .../$cwd"
}
