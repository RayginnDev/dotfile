# Auto start Hyprland on tty1
if test -z "$DISPLAY" ;and test "$XDG_VTNR" -eq 1
    mkdir -p ~/.cache
    # CachyOS provides start-hyprland; vanilla Arch uses the Hyprland binary.
    if command -q start-hyprland
        exec start-hyprland > ~/.cache/hyprland.log 2>&1
    else
        exec Hyprland > ~/.cache/hyprland.log 2>&1
    end
end
