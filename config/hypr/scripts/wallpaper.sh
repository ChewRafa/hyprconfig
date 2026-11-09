#!/bin/bash
# Rofi wallpaper picker for hyprpaper 0.8.4 + Hyprland 0.55.2
# Mirrored on all monitors (monitor = empty). Works around hyprctl IPC hang
# where second `hyprctl hyprpaper wallpaper` hangs/deadlocks (99% CPU, then
# "failed to connect"). Instead of IPC, rewrites hyprpaper.conf and restarts daemon.

set -e
dir="$HOME/Pictures/Wallpapers"
conf="$HOME/.config/hypr/hyprpaper.conf"

if [[ ! -d "$dir" ]]; then
    notify-send "Wallpaper picker" "No wallpaper directory: $dir"
    exit 1
fi

wallpaper="$(find "$dir" -maxdepth 1 -type f \
    \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) \
    | sort | rofi -dmenu -p "Wallpaper")"

[[ -z "$wallpaper" ]] && exit 0

if [[ ! -f "$wallpaper" ]]; then
    notify-send "Wallpaper picker" "Not a file: $wallpaper"
    exit 1
fi

# Resolve to absolute path (hyprpaper does not expand ~ reliably; needs absolute)
wallpaper_abs="$(realpath -m "$wallpaper")"

# Write hyprpaper.conf in new block syntax (hyprpaper 0.8.4). Old `preload =`/`wallpaper = HDMI-A-1,...` is deprecated.
# `monitor =` empty = fallback for all monitors (mirrored).
cat > "$conf" <<EOF
# ~/.config/hypr/hyprpaper.conf
# Managed by scripts/wallpaper.sh (mirrored on all monitors)
wallpaper {
    monitor =
    path = $wallpaper_abs
    fit_mode = cover
}
EOF

# Restart hyprpaper to apply new config without using buggy `hyprctl hyprpaper wallpaper` IPC.
# `hyprctl` 0.55.2 only advertises `wallpaper` but proxy deadlocks on 2nd call; 0.8.4 expects Hyprland >=0.56.
pkill hyprpaper 2>/dev/null || true
sleep 0.4
# Remove stale socket if present after kill
rm -f "/run/user/$(id -u)/hypr/${HYPRLAND_INSTANCE_SIGNATURE}/.hyprpaper.sock" 2>/dev/null || true
nohup hyprpaper >/dev/null 2>&1 &
# Give daemon time to claim layer
sleep 0.8

if ! pgrep -x hyprpaper >/dev/null 2>&1; then
    notify-send "Wallpaper picker" "hyprpaper failed to start"
    exit 1
fi

mkdir -p ~/.cache
echo "$wallpaper_abs" > ~/.cache/hyprpaper_last
notify-send "Wallpaper picker" "Wallpaper set: $(basename "$wallpaper_abs")" -t 1500 2>/dev/null || true
