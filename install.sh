#!/usr/bin/env bash
#
# CachyOS / Arch Linux installer for this Hyprland rice.
#
#   ./install.sh          copy the dotfiles (existing configs are backed up)
#   ./install.sh --deps   also install the packages used by the rice
#
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
BACKUP_DIR="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"
INSTALL_DEPS=0

for arg in "$@"; do
    case "$arg" in
        --deps) INSTALL_DEPS=1 ;;
        -h|--help)
            sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//'
            exit 0
            ;;
        *)
            echo "Unknown option: $arg" >&2
            exit 1
            ;;
    esac
done

if ! command -v pacman >/dev/null 2>&1; then
    echo "error: pacman not found. This rice targets CachyOS / Arch Linux." >&2
    exit 1
fi

if [ -r /etc/os-release ]; then
    # shellcheck disable=SC1091
    . /etc/os-release
    echo "Detected: ${PRETTY_NAME:-Linux}"
fi

if [ "$INSTALL_DEPS" -eq 1 ]; then
    echo "Installing packages..."
    sudo pacman -S --needed \
        hyprland hyprlock hypridle xdg-desktop-portal-hyprland hyprpolkitagent \
        waybar nwg-dock-hyprland \
        kitty yazi fastfetch starship zsh fish eza \
        rofi swww swaync cliphist wl-clipboard jq \
        brightnessctl playerctl pavucontrol network-manager-applet \
        wlogout hyprshot snixembed \
        nautilus firefox code evince \
        imagemagick chafa \
        ttf-jetbrains-mono-nerd ttf-cascadia-code-nerd \
        noto-fonts noto-fonts-emoji
fi

echo "Backing up existing configs to $BACKUP_DIR"
mkdir -p "$BACKUP_DIR"
for item in fastfetch fish hypr kitty nwg-dock-hyprland dock radiq starship waybar yazi; do
    if [ -e "$CONFIG_DIR/$item" ]; then
        cp -a "$CONFIG_DIR/$item" "$BACKUP_DIR/"
    fi
done
if [ -f "$HOME/.zshrc" ]; then
    cp -a "$HOME/.zshrc" "$BACKUP_DIR/.zshrc"
fi

echo "Copying dotfiles..."
mkdir -p "$CONFIG_DIR"
cp -a "$ROOT_DIR/.config/." "$CONFIG_DIR/"
cp -a "$ROOT_DIR/.zshrc" "$HOME/.zshrc"

chmod +x "$CONFIG_DIR"/waybar/scripts/*.sh 2>/dev/null || true
chmod +x "$CONFIG_DIR"/dock/launch.sh 2>/dev/null || true

echo
echo "Done. Log out and back in (or restart Hyprland), then restart Waybar."
echo "Dock: ~/.config/dock/launch.sh  (pinned apps: ~/.config/dock/pinned)"
