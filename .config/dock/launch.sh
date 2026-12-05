#!/usr/bin/env bash
# CachyOS dock launcher (nwg-dock-hyprland)
#
# Pinned entries live in ~/.config/dock/pinned as application class names
# (the same values you see in `hyprctl clients`). On first run this script
# seeds ~/.cache/nwg-dock-pinned, keeping only apps that are installed.
#
# Usage:
#   launch.sh              start the dock
#   launch.sh --reseed     apply changes made to ~/.config/dock/pinned
#   launch.sh --help       show this help
#
# You can also right-click an icon in the dock to pin/unpin it at runtime.

set -u

config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/dock"
cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}"
pinned_file="$cache_dir/nwg-dock-pinned"
logo="$config_dir/assets/cachyos.png"
css="style.css"
reseed=0

case "${1:-}" in
    --reseed) reseed=1 ;;
    -h|--help)
        printf '%s\n' \
            "Usage: launch.sh [--reseed]" \
            "" \
            "  (no option)  start the dock" \
            "  --reseed     re-read ~/.config/dock/pinned and restart the dock" \
            "" \
            "Pinned apps file: $config_dir/pinned"
        exit 0
        ;;
    "") ;;
    *)
        echo "Unknown option: $1 (try --help)" >&2
        exit 1
        ;;
esac

if ! command -v nwg-dock-hyprland >/dev/null 2>&1; then
    notify-send "Dock" "nwg-dock-hyprland is not installed (pacman -S nwg-dock-hyprland)" 2>/dev/null || true
    exit 1
fi

mkdir -p "$cache_dir"

# First run or explicit reseed: copy the curated list, but keep only apps
# whose .desktop file exists.
if [ "$reseed" -eq 1 ] || [ ! -f "$pinned_file" ]; then
    : > "$pinned_file"
    while IFS= read -r app; do
        [ -z "$app" ] && continue
        case "$app" in \#*) continue ;; esac
        if [ -f "/usr/share/applications/$app.desktop" ] \
            || [ -f "$HOME/.local/share/applications/$app.desktop" ] \
            || [ -f "/usr/local/share/applications/$app.desktop" ] \
            || [ -f "/var/lib/flatpak/exports/share/applications/$app.desktop" ]; then
            printf '%s\n' "$app" >> "$pinned_file"
        fi
    done < "$config_dir/pinned"
fi

# A running dock keeps the old cache in memory; restart it after a reseed.
if [ "$reseed" -eq 1 ]; then
    pkill -f nwg-dock-hyprland 2>/dev/null || true
    sleep 0.3
fi

exec nwg-dock-hyprland \
    -p bottom \
    -l top \
    -a center \
    -i 38 \
    -mb 8 \
    -ml 12 \
    -mr 12 \
    -lp start \
    -ico "$logo" \
    -c "rofi -show drun" \
    -s "$css"
