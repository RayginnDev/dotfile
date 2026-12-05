
if command -v fastfetch >/dev/null 2>&1; then
    echo ""
    fastfetch
fi

# =========== for auto completion
autoload -Uz compinit
compinit

if command -v starship >/dev/null 2>&1; then
    eval "$(starship init zsh)"
fi
