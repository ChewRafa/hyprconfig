# Hyprland Desktop Config

A shareable Hyprland setup for **Debian 13 (trixie)** using the packaged
Hyprland stack from **trixie-backports**. It includes a Waybar status bar,
wlogout power menu, hyprlock screen locker, hyprpaper wallpaper rotation,
rofi/wofi launchers, terminal configs, and a few small desktop utilities.

The repository is sanitized: personal paths, usernames, hostnames, IP
addresses, coordinates, wallpapers, and SMB bookmarks are not included.

## Tested with

- Debian GNU/Linux 13 (trixie)
- Hyprland 0.55.2 (`trixie-backports`)
- hyprpaper 0.8.4, hyprlock 0.9.6
- Waybar 0.12.0
- GDM / Wayland session

## Features

- Dwindle tiling with gaps, rounded corners, blur, shadows, and animations
- Waybar with workspaces, taskbar, window title, keyboard layout, weather,
  volume, network, and clock
- wlogout power menu with icon-only buttons
- hyprlock with time, date, media controls, and a password cursor
- hyprpaper wallpaper picker and 5-minute random rotation
- rofi and wofi launchers
- Clipboard history with `cliphist`
- Screenshots with `grim` and `slurp`
- Media keys through `wpctl` and `playerctl`
- GTK3 dark theme overrides and Papirus-Dark icons
- Optional Quickshell wallpaper picker under `extras/`

## Repository layout

```text
.
├── AGENTS.md                 # instructions for AI agents
├── README.md
├── LICENSE                   # GPLv3
├── install.sh                # copy configs into ~/.config
├── scripts/
│   ├── install-deps.sh       # Debian package installation
│   └── install-fonts.sh      # Nerd Fonts
├── config/
│   ├── hypr/                 # Hyprland, keybinds, rules, lock, wallpaper
│   ├── waybar/               # status bar
│   ├── wlogout/              # power menu
│   ├── rofi/                 # launcher and clipboard picker
│   ├── wofi/                 # app launcher
│   ├── kitty/                # terminal
│   ├── alacritty/            # terminal
│   ├── btop/                 # system monitor
│   ├── cava/                 # audio visualizer
│   ├── nwg-look/             # GTK settings tool
│   └── gtk-3.0/              # GTK theme overrides
├── wallpapers/
│   ├── default.png           # generated placeholder
│   └── README.md
└── extras/
    └── quickshell/           # optional, not installed by default
```

## Quick start

```bash
git clone <your-repo-url> ~/Code/hyprconfig
cd ~/Code/hyprconfig

./scripts/install-deps.sh     # Debian packages; uses sudo
./scripts/install-fonts.sh    # Nerd Fonts into ~/.local/share/fonts
./install.sh                  # copy configs into ~/.config

# log out and choose "Hyprland" in GDM
```

`install.sh` backs up existing files to
`~/.config-backups/YYYY-MM-DD_HH-MM-SS/` before replacing them.

### install.sh options

| Option | Meaning |
| --- | --- |
| `--dry-run` | Show what would be copied without changing anything |
| `--no-backup` | Remove existing files instead of backing them up |
| `--with-extras` | Also install `extras/quickshell` into `~/.config/quickshell` |
| `--reload` | Run `hyprctl reload` if Hyprland is running |
| `-h`, `--help` | Show help |

## Manual installation

If you prefer not to run the installer, copy the directories from `config/`
into `~/.config/`, then replace every `/home/user` placeholder with your real
home path:

```bash
grep -RIl '/home/user' ~/.config/hypr ~/.config/wlogout ~/.config/quickshell
```

Make the scripts executable:

```bash
chmod +x ~/.config/hypr/scripts/*.sh ~/.config/waybar/scripts/*.sh
```

## Post-install configuration

### Monitors

List your outputs:

```bash
hyprctl monitors all
```

Edit `~/.config/hypr/monitors.conf`. The default rule auto-configures every
connected display:

```ini
monitor = , preferred, auto, 1
```

Replace it with explicit rules for a fixed layout.

### Wallpapers

Put images in `~/Pictures/Wallpapers/` (`jpg`, `jpeg`, `png`, `webp`).

- `SUPER + W` — rofi wallpaper picker
- `SUPER + CTRL + W` — random wallpaper now
- The background changes automatically every 300 seconds

The wallpaper scripts rewrite `~/.config/hypr/hyprpaper.conf` and restart
hyprpaper. This works around a `hyprctl hyprpaper` IPC deadlock on
Hyprland 0.55.2 with hyprpaper 0.8.4.

### Weather

Waybar uses `config/waybar/wittr.sh`. Set `WTTR_LOCATION` to your city, using
`+` for spaces:

```bash
export WTTR_LOCATION="New+York"
```

The default is `London` so the repository does not expose a real location.
You can also edit the script directly.

### Keyboard layout

Edit the `input` block in `~/.config/hypr/hyprland.conf`:

```ini
input {
    kb_layout = us,latam
    ...
}
```

The hyprlock layout indicator uses `$LAYOUT[us,latam]`; adjust it to match.

### Default applications

Edit these variables in `~/.config/hypr/hyprland.conf`:

```ini
$terminal = alacritty
$menu = wofi --show drun
$fileManager = nautilus
$browser = firefox
```

On Debian, `firefox-esr` provides `/usr/bin/firefox` through a diversion, so
the `firefox` command normally works after installing the dependencies.

### Timezone

The Waybar clock uses the system timezone. Set it with:

```bash
sudo timedatectl set-timezone <Region/City>
```

### Polkit agent

The default path in `hyprland.conf` is Debian-specific:

```ini
exec-once = /usr/lib/x86_64-linux-gnu/libexec/polkit-kde-authentication-agent-1
```

On another distribution, find the agent with:

```bash
command -v polkit-kde-authentication-agent-1
```

and update the `exec-once` line.

### Waybar variants

- `config/waybar/config` — active full bar
- `config/waybar/config.minimal.jsonc` — alternative compact bar

To use the compact bar:

```bash
cp ~/.config/waybar/config.minimal.jsonc ~/.config/waybar/config
```

The original configuration used `wlr/workspaces` and `sway/workspaces`, which
do not work on Hyprland. This repository uses `hyprland/workspaces` instead.

## Keybindings

| Key | Action |
| --- | --- |
| `SUPER + T` | Terminal (Alacritty) |
| `SUPER + D` | App menu (wofi) |
| `SUPER + E` | File manager (Nautilus) |
| `SUPER + B` | Browser (Firefox) |
| `SUPER + Q` | Close window |
| `SUPER + F` | Toggle fullscreen |
| `SUPER + SPACE` | Toggle floating and center |
| `SUPER + O` | Window opacity picker |
| `SUPER + W` | Wallpaper picker |
| `SUPER + CTRL + W` | Random wallpaper |
| `SUPER + H/J/K/L` | Focus left/down/up/right |
| `SUPER + SHIFT + H/J/K/L` | Move window |
| `SUPER + CTRL + H/J/K/L` | Resize window |
| `SUPER + 1..0` | Switch workspace 1–10 |
| `SUPER + SHIFT + 1..0` | Move window to workspace 1–10 |
| `PRINT` | Full screenshot to `~/Pictures` |
| `SHIFT + PRINT` | Region screenshot |
| `SUPER + V` | Clipboard history (rofi + cliphist) |
| `SUPER + Z` | Switch keyboard layout |
| `SUPER + TAB` | Lock screen (hyprlock) |
| `SUPER + ESC` | Power menu (wlogout) |
| `SUPER + SHIFT + E` | Exit Hyprland |
| `SUPER + SHIFT + C` | Reload config |
| `SUPER + SHIFT + W` | Toggle Waybar |

A printable version is available at `config/hypr/cheatsheet.html`.

## Troubleshooting

### Hyprland fails to start

Check the config syntax:

```bash
hyprctl configerrors
```

If Hyprland is not running, start it from a TTY with `Hyprland` and read the
log output.

### Waybar modules are missing

Run Waybar in trace mode:

```bash
waybar -l trace
```

The config should report `hyprland/workspaces`, not `wlr/workspaces` or
`sway/workspaces`.

### Fonts look wrong

Run:

```bash
fc-cache -fv ~/.local/share/fonts
fc-list | grep -i 'JetBrainsMono Nerd Font'
```

The expected families are `JetBrainsMono Nerd Font`, `BlexMono Nerd Font`,
and `Symbols Nerd Font`.

### wlogout icons are missing

`install.sh` replaces `/home/user` in `config/wlogout/style.css` with your
real home path. Check the installed file:

```bash
grep background-image ~/.config/wlogout/style.css
```

### Weather shows the wrong place

Set `WTTR_LOCATION` or edit `~/.config/waybar/wittr.sh`.

### Screenshots do not save

Ensure `~/Pictures` exists and `grim`/`slurp` are installed:

```bash
mkdir -p ~/Pictures
```

### hyprpaper keeps restarting

This is expected. The wallpaper scripts intentionally restart hyprpaper to
avoid the IPC deadlock described above. Check the log with:

```bash
journalctl --user -xe | grep hyprpaper
```

## Privacy and sanitization

This repository intentionally does not contain:

- Real usernames or home paths in config files (uses `/home/user`; `install.sh` substitutes)
- Hostnames, IP addresses, or SMB share bookmarks
- Email addresses or personal names inside config files
- Precise weather coordinates (defaults to `London`)
- A hard-coded timezone (uses the system timezone)
- Personal wallpapers
- Machine-specific monitor serial numbers or arrangements
- The upstream `alacritty/themes` clone (52 MB)

The Git author identity belongs to the repository owner and is visible in the
commit metadata. If you fork the repository, set your own identity:

```bash
git config user.name "Your Name"
git config user.email "you@example.com"
```

The wofi stylesheet retains its upstream Gruvbox attribution.

## License

Copyright (C) 2026 Rafael Ramirez.

This project is free software licensed under the GNU General Public License,
version 3 or later. See [LICENSE](LICENSE).

## Credits

- [Hyprland](https://hyprland.org/)
- [Waybar](https://github.com/Alexays/Waybar)
- [wlogout](https://github.com/ArtsyMacaw/wlogout)
- [rofi](https://github.com/davatorium/rofi)
- [wofi](https://hg.sr.ht/~scoopta/wofi)
- [Kitty](https://sw.kovidgoyal.net/kitty/)
- [Alacritty](https://alacritty.org/)
- [btop](https://github.com/aristocratos/btop)
- [cava](https://github.com/karlstav/cava)
- [Nerd Fonts](https://www.nerdfonts.com/)
- wofi Gruvbox Base16 theme by Dawid Kurek and morhetz
