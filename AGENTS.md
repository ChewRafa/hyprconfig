# Agent Instructions

This repository contains a sanitized Hyprland desktop setup for Debian 13
(trixie). It is intended to be cloned, inspected, installed, and customized by
both humans and AI agents.

## Goals

When working in this repository, you should be able to:

1. Explain the layout and purpose of each config directory.
2. Install the required packages on Debian 13.
3. Copy the configs into `~/.config` without destroying existing files.
4. Configure monitors, wallpapers, weather, keyboard layout, and default apps.
5. Verify that Hyprland, Waybar, and the helper scripts are working.
6. Keep the repository free of personal or machine-specific data.

## Hard rules

- **Never commit secrets or personal data to repository files.** This includes
  real usernames, home paths, hostnames, IP addresses, email addresses,
  tokens, SSH keys, personal wallpapers, browser profiles, and SMB/NFS
  bookmarks. The Git author identity and the copyright notice are the only
  intentional exceptions.
- **Keep `/home/user` placeholders.** Do not replace them with a real home
  directory in committed files. `install.sh` performs that substitution at
  install time.
- **Do not hard-code a location.** Weather must use `WTTR_LOCATION` with a
  neutral default (`London`). Do not add precise coordinates.
- **Do not hard-code a timezone.** Let the Waybar clock use the system
  timezone, or document how to change it with `timedatectl`.
- **Do not run destructive commands** such as `rm -rf ~/.config`, `git reset
  --hard` on a user's tree, or `--no-backup` installs unless the user
  explicitly asks.
- **Do not modify files outside the repository** during development. The
  exception is running `install.sh`, which copies files into `~/.config` and
  backs up existing ones.
- **Do not change the Git author identity** unless the repository owner
  explicitly asks.
- **Keep the GPLv3 license.** Do not remove `LICENSE` or relicense the project.
- **Do not install optional extras by default.** Quickshell lives under
  `extras/` and requires software that is not packaged in Debian.

## Repository map

| Path | Purpose |
| --- | --- |
| `config/hypr/hyprland.conf` | Main Hyprland config; sources the files below |
| `config/hypr/monitors.conf` | Monitor rules; auto-configures by default |
| `config/hypr/keybinds.conf` | Keyboard and mouse bindings |
| `config/hypr/rules.conf` | Window and layer rules; opacity variable |
| `config/hypr/hyprlock.conf` | Lock screen |
| `config/hypr/hyprpaper.conf` | Wallpaper template; rewritten by scripts |
| `config/hypr/scripts/` | Wallpaper, opacity, float, media helpers |
| `config/waybar/config` | Active Waybar layout |
| `config/waybar/config.minimal.jsonc` | Alternative compact layout |
| `config/waybar/scripts/` | Audio and GPU helpers |
| `config/waybar/wittr.sh` | Weather module |
| `config/wlogout/` | Power menu layout, style, icons |
| `config/rofi/`, `config/wofi/` | Launchers |
| `config/kitty/`, `config/alacritty/` | Terminal configs |
| `config/btop/`, `config/cava/` | System monitor and visualizer |
| `config/gtk-3.0/` | GTK dark theme overrides |
| `config/nwg-look/` | GTK settings tool config |
| `wallpapers/` | Placeholder wallpaper and usage notes |
| `extras/quickshell/` | Optional wallpaper picker; not installed by default |
| `scripts/install-deps.sh` | Debian package installation |
| `scripts/install-fonts.sh` | Nerd Fonts installation |
| `install.sh` | Copy configs into `~/.config` with backups |

## Preconditions

- Debian 13 (trixie), preferably a fresh install.
- A Wayland-capable session and GDM (or another display manager).
- `sudo` access for package installation.
- Network access for apt and the font downloads.
- Do not run `install.sh` as root. It must run as the target user so that
  `$HOME` and `~/.config` resolve correctly.

Check the OS:

```bash
cat /etc/os-release
```

## Installation workflow

Run these from the repository root:

```bash
./scripts/install-deps.sh
./scripts/install-fonts.sh
./install.sh --dry-run
./install.sh
```

Then log out and select the Hyprland session in GDM.

### What each step does

1. `install-deps.sh`
   - Updates apt.
   - Enables `trixie-backports` if needed.
   - Installs Hyprland, hyprpaper, hyprlock, portals, Waybar, launchers,
     terminals, fonts, and helper packages.
2. `install-fonts.sh`
   - Downloads JetBrainsMono Nerd Font, BlexMono (IBM Plex Mono patched), and
     Symbols Nerd Font.
   - Installs them into `${XDG_DATA_HOME:-$HOME/.local/share}/fonts`.
   - Runs `fc-cache`.
3. `install.sh`
   - Copies every file under `config/` into `~/.config/`.
   - Backs up existing files to `~/.config-backups/<timestamp>/`.
   - Replaces `/home/user` with the real `$HOME` in text files.
   - Copies `wallpapers/default.png` to `~/Pictures/Wallpapers/` if missing.
   - Makes the helper scripts executable.
   - Optionally runs `hyprctl reload` with `--reload`.

### Safe reinstall

```bash
./install.sh --dry-run
./install.sh
```

Existing files are backed up automatically. If the user wants to discard their
current config, ask before using `--no-backup`.

## Configuration tasks

### Monitors

```bash
hyprctl monitors all
```

Edit `~/.config/hypr/monitors.conf`. The default is:

```ini
monitor = , preferred, auto, 1
```

Use explicit rules for fixed layouts, mirroring, or disabling a panel.

### Wallpapers

```bash
mkdir -p ~/Pictures/Wallpapers
```

Add images, then use `SUPER + W` (picker) or `SUPER + CTRL + W` (random).
The scripts rewrite `~/.config/hypr/hyprpaper.conf` and restart hyprpaper.

### Weather

Edit `~/.config/waybar/wittr.sh` or export `WTTR_LOCATION`:

```bash
export WTTR_LOCATION="New+York"
```

Do not add precise coordinates to the repository.

### Keyboard layout

Edit the `input` block in `~/.config/hypr/hyprland.conf`. Also update the
hyprlock `$LAYOUT[...]` label to match.

### Default applications

Edit these variables in `~/.config/hypr/hyprland.conf`:

```ini
$terminal = alacritty
$menu = wofi --show drun
$fileManager = nautilus
$browser = firefox
```

### Polkit agent

The Debian path is:

```ini
exec-once = /usr/lib/x86_64-linux-gnu/libexec/polkit-kde-authentication-agent-1
```

If the path differs, locate it with:

```bash
command -v polkit-kde-authentication-agent-1
```

### Waybar variants

To switch to the compact layout:

```bash
cp ~/.config/waybar/config.minimal.jsonc ~/.config/waybar/config
```

The active config uses `hyprland/workspaces`. Do not reintroduce
`wlr/workspaces` or `sway/workspaces`; they do not work on Hyprland.

## Verification

Run these checks after installation:

```bash
bash -n install.sh scripts/*.sh
jq empty config/waybar/config config/waybar/config.minimal.jsonc
```

With Hyprland running:

```bash
hyprctl configerrors
hyprctl reload
waybar -l trace
```

Expected Waybar output should mention `hyprland/workspaces` and should not
report `Unknown module: wlr/workspaces` or a missing Sway socket.

Check fonts:

```bash
fc-list | grep -i 'JetBrainsMono Nerd Font'
fc-list | grep -i 'BlexMono Nerd Font'
```

Check the wallpaper scripts:

```bash
~/.config/hypr/scripts/random-wallpaper.sh
~/.config/hypr/scripts/wallpaper.sh
```

## Troubleshooting

| Symptom | Check |
| --- | --- |
| Hyprland will not start | `hyprctl configerrors`; start from a TTY with `Hyprland` |
| Waybar has no workspaces | Ensure `hyprland/workspaces` is in `config/waybar/config` |
| Waybar weather is blank | `curl -s 'wttr.in/London?format=%t'`; check `WTTR_LOCATION` |
| Icons are missing | Run `scripts/install-fonts.sh`; check `fc-cache` |
| wlogout icons are missing | `install.sh` substitutes `/home/user` in `style.css` |
| hyprpaper restarts repeatedly | Expected workaround for the 0.8.4 IPC deadlock |
| No audio | Check `wpctl status`; install PipeWire/WirePlumber |
| Polkit prompts do not appear | Verify the polkit agent path in `hyprland.conf` |

## Privacy checklist

Before committing, search the tree for personal data:

```bash
grep -RInE '/home/[A-Za-z0-9._-]+' --exclude-dir=.git .
grep -RInE '([0-9]{1,3}\.){3}[0-9]{1,3}' --exclude-dir=.git .
grep -RInE '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}' --exclude-dir=.git .
```

Allowed exceptions:

- `/home/user` placeholders.
- The repository owner's Git author identity, which is stored in Git metadata
  rather than in the tracked files.
- The copyright notice in `README.md`.

Do not commit:

- `config/gtk-4.0/servers` (private SMB bookmarks)
- `config/gtk-3.0/bookmarks` (personal paths)
- `config/alacritty/themes/` (large upstream clone)
- `config/btop/btop.log`
- Personal wallpapers
- Any `*.bak` or autosave file

## Git conventions

- The repository is authored by its owner. Do not change the Git author
  identity unless the owner explicitly asks.
- Keep commits focused and descriptive, for example:
  - `hypr: fix polkit agent path`
  - `waybar: replace unsupported workspaces module`
  - `docs: document monitor configuration`
- Do not rewrite history or force-push a user's branch unless asked.
- Do not add generated caches, logs, or personal files.

## Optional extras

`extras/quickshell/hyprquickpaper/` is a Quickshell wallpaper picker. It is
not installed by default because Quickshell and `awww` are not packaged in
Debian 13. Install it only if the user asks:

```bash
./install.sh --with-extras
```

Then install Quickshell and `awww` separately, and update
`~/.config/quickshell/hyprquickpaper/config.json` if needed.

## Do not

- Do not run `install.sh` as root.
- Do not delete a user's existing config without a backup.
- Do not add real names, emails, hostnames, IPs, or coordinates to repository
  files. The Git author identity and the copyright notice are the only
  exceptions.
- Do not replace `/home/user` with a real path in the repository.
- Do not reintroduce `wlr/workspaces` or `sway/workspaces`.
- Do not remove the GPLv3 license.
- Do not commit personal wallpapers or GTK/SMB bookmarks.
