# CachyOS Hyprland Rice

> If this repo helps you, please **star it** and **follow me on GitHub**: [@israrkhan-cys](https://github.com/israrkhan-cys)

Personal dotfiles and desktop setup for **CachyOS (Arch-based) + Hyprland**.

This version is tuned for CachyOS while remaining fully usable on Arch Linux:
the package manager is still `pacman`, the polkit agent prefers CachyOS'
`hyprpolkitagent`, and the launcher/session scripts fall back to the standard
Arch binaries when needed.

## Preview

![Desktop preview](Previews/p1.png)
![Desktop preview](Previews/p2.png)

> The screenshots are from the original setup. In this version the Waybar is
> monochrome (one accent colour) and a CachyOS dock is added at the bottom.

## Overview

This repo contains my personal Hyprland rice, including:

- `hypr` (Hyprland, hyprlock, hypridle)
- `waybar` (single-colour theme)
- `dock` + `nwg-dock-hyprland` (CachyOS logo, pinned and running apps)
- `kitty`
- `yazi`
- `fastfetch` (uses `1.png` as the logo)
- `starship`
- `radiq`
- `.zshrc`

## Platform

- **OS:** CachyOS (Arch-based)
- **Compositor:** Hyprland
- **Bar:** Waybar
- **Dock:** nwg-dock-hyprland

## Directory layout

```text
.config/
  dock/                 # dock launcher, pinned list, CachyOS logo
  fastfetch/            # config.jsonc + 1.png
  fish/
  hypr/
  kitty/
  nwg-dock-hyprland/    # dock style.css
  radiq/
  starship/
  waybar/
  yazi/
install.sh
.zshrc
```

## Requirements

Install the tools used by this rice before copying configs:

- hyprland, hyprlock, hypridle, xdg-desktop-portal-hyprland
- hyprpolkitagent (or polkit-kde-agent)
- waybar
- nwg-dock-hyprland
- kitty
- yazi
- fastfetch
- starship
- zsh, fish
- eza (optional `ls` alias)
- rofi (launcher + Waybar WiFi script)
- swww (wallpaper daemon)
- swaync (notifications)
- cliphist, wl-clipboard
- brightnessctl, playerctl, pavucontrol
- network-manager-applet
- wlogout, hyprshot, snixembed
- nautilus, firefox, code, evince (used by the default keybindings)
- imagemagick or chafa (image logo in fastfetch)
- Nerd Fonts (JetBrainsMono and CaskaydiaCove)

Optional / AUR packages used by some app entries:

- `google-chrome`
- `spotify`
- `radiq` (radial app launcher)

CachyOS has `nwg-dock-hyprland`, `hyprshot`, `snixembed`, `hyprpolkitagent`
and the Nerd Font packages in its repositories.

## Installation

### Quick install (CachyOS / Arch)

```bash
git clone https://github.com/israrkhan-cys/Arch-_hyprland_rice.git
cd Arch-_hyprland_rice
chmod +x install.sh
./install.sh --deps
```

`--deps` installs the packages listed above with `pacman`. If you already have
them, run `./install.sh` without `--deps`. Existing configs are backed up to
`~/.config-backup-<date>`.

After the copy:

- Log out and back in (or restart Hyprland)
- Restart Waybar with `pkill waybar; waybar &`
- The dock starts automatically from `~/.config/dock/launch.sh`

### Manual install

1. Backup your current configs:
   ```bash
   mkdir -p ~/.config-backup
   cp -r ~/.config/hypr ~/.config/waybar ~/.config/kitty ~/.config/yazi \
         ~/.config/fastfetch ~/.config/starship ~/.config/nwg-dock-hyprland \
         ~/.config/dock ~/.config-backup/ 2>/dev/null
   cp ~/.zshrc ~/.config-backup/.zshrc 2>/dev/null
   ```
2. Clone this repo:
   ```bash
   git clone https://github.com/israrkhan-cys/Arch-_hyprland_rice.git
   cd Arch-_hyprland_rice
   ```
3. Copy configs:
   ```bash
   cp -r .config/* ~/.config/
   cp .zshrc ~/
   chmod +x ~/.config/dock/launch.sh ~/.config/waybar/scripts/*.sh
   ```
4. Reload your session:
   - Restart Hyprland (or log out/in)
   - Restart waybar
   - Reopen terminal

## Single-colour Waybar

The whole bar uses **one colour**. All module-specific colours and inline
`<span color="...">` values have been removed.

To recolour the entire bar, change one line in
`~/.config/waybar/colors.css`:

```css
@define-color accent #5eead4;
```

Every background, border and hover state is derived from that value with
transparency, so the bar stays monochrome.

## Dock

The bottom dock uses `nwg-dock-hyprland` and is started by
`~/.config/dock/launch.sh`. It was chosen because it natively handles both
pinned buttons and running clients without showing the same app twice.

- **Distro logo:** `.config/dock/assets/cachyos.png` (official CachyOS logo,
  GPL-2.0+, sourced from Wikimedia Commons)
- **Launcher:** clicking the logo opens `rofi -show drun`
- **Pinned apps:** `.config/dock/pinned` (application class names)
- **Running apps:** shown automatically
- **Separator:** CSS border after the logo
- **Theme:** `.config/nwg-dock-hyprland/style.css` (same single accent colour)

On first start, `launch.sh` copies the installed apps from
`.config/dock/pinned` to `~/.cache/nwg-dock-pinned`, keeping only apps whose
`.desktop` file exists.

### Choose pinned apps

Pinned apps are configured in `~/.config/dock/pinned`, one Hyprland class name
per line:

```text
kitty
firefox
code
org.gnome.Nautilus
```

- **Add** a line to pin an app.
- **Remove** a line to unpin it.
- The order of the lines is the order of the pinned icons.
- Apps that are not installed are skipped automatically.

After editing the file, apply the changes and restart the dock:

```bash
~/.config/dock/launch.sh --reseed &
```

You can also right-click an icon directly in the dock to pin/unpin it at
runtime. To find the class name of an open window:

```bash
hyprctl clients -j | jq -r '.[].class' | sort -u
```

Without `jq`:

```bash
hyprctl clients | grep -E '^\s*class:'
```

The runtime cache is `~/.cache/nwg-dock-pinned`; `--reseed` regenerates it from
`~/.config/dock/pinned`.

If you use a different app launcher, edit the `-c "rofi -show drun"` line in
`launch.sh`.

## Fastfetch logo

Fastfetch uses the image `~/.config/fastfetch/1.png`:

```jsonc
"logo": {
    "source": "~/.config/fastfetch/1.png",
    "type": "auto",
    "height": 20
}
```

`type: "auto"` works in kitty and other terminals that support an image
protocol. Install `imagemagick` or `chafa` if the image does not appear.
The OS line uses the CachyOS Nerd Font glyph (``, Nerd Fonts 3.5+).

## Radiq - App launcher

A Wayland-native, game-inspired radial application launcher designed for
Hyprland.

- Link: [radiq](https://github.com/israrkhan-cys/radiq)
- Install with an AUR helper: `yay -S radiq` (or `paru -S radiq`)

## Notes

This setup reflects my personal workflow, so feel free to fork and adjust it to
your own taste.
