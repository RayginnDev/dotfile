# Commands to run in interactive sessions can go here
if status is-interactive
    # No greeting
    set fish_greeting
    if command -q fastfetch
        fastfetch
    end
    # Use starship
    function starship_transient_prompt_func
        starship module character
    end
    if test "$TERM" != "linux"; and command -q starship
        starship init fish | source
        enable_transience
    end
    
    # Colors
    if test -f ~/.local/state/quickshell/user/generated/terminal/sequences.txt
        cat ~/.local/state/quickshell/user/generated/terminal/sequences.txt
    end

    # Aliases
    # kitty doesn't clear properly so we need to do this weird printing
    alias clear "printf '\033[2J\033[3J\033[1;1H'"
    alias celar "printf '\033[2J\033[3J\033[1;1H'"
    alias claer "printf '\033[2J\033[3J\033[1;1H'"
    alias pamcan pacman
    if command -q qs
        alias q 'qs -c ii'
    end
    
  
    if test "$TERM" != "linux"; and command -q eza
        alias ls 'eza --icons'
    end
    
end



