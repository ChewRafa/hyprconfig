#!/bin/bash
# Random wallpaper changer for hyprpaper 0.8.4 + Hyprland 0.55.2.
# Uses the same workaround as wallpaper.sh: rewrites hyprpaper.conf and
# restarts the daemon, because the `hyprctl hyprpaper` IPC deadlocks on this
# version combination.
#
# Usage:
#   random-wallpaper.sh           Change once and notify (keybinding).
#   random-wallpaper.sh --loop    Change now, then every WALLPAPER_INTERVAL s.
#
# Environment:
#   WALLPAPER_INTERVAL  Seconds between changes in --loop mode (default 300).

set -euo pipefail

dir="$HOME/Pictures/Wallpapers"
conf="$HOME/.config/hypr/hyprpaper.conf"
cache="$HOME/.cache/hyprpaper_last"
interval="${WALLPAPER_INTERVAL:-300}"

notify() {
    notify-send "Random wallpaper" "$1" -t 1500 2>/dev/null || true
}

list_wallpapers() {
    find "$dir" -maxdepth 1 -type f \
        \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \)
}

apply_wallpaper() {
    local wallpaper_abs
    wallpaper_abs="$(realpath -m "$1")"

    # Write hyprpaper.conf in block syntax (hyprpaper 0.8.4).
    # Empty `monitor =` mirrors the wallpaper on all monitors.
    cat > "$conf" <<EOF
# ~/.config/hypr/hyprpaper.conf
# Managed by scripts/random-wallpaper.sh (mirrored on all monitors)
wallpaper {
    monitor =
    path = $wallpaper_abs
    fit_mode = cover
}
EOF

    # Restart hyprpaper instead of using the buggy IPC (see wallpaper.sh).
    pkill hyprpaper 2>/dev/null || true
    sleep 0.4
    rm -f "/run/user/$(id -u)/hypr/${HYPRLAND_INSTANCE_SIGNATURE:-}/.hyprpaper.sock" 2>/dev/null || true
    # Close the loop lock fd (9) so the daemon does not inherit and hold it.
    nohup hyprpaper 9>&- >/dev/null 2>&1 &
    sleep 0.8

    if ! pgrep -x hyprpaper >/dev/null 2>&1; then
        notify "hyprpaper failed to start"
        return 1
    fi

    mkdir -p "$(dirname "$cache")"
    printf '%s\n' "$wallpaper_abs" > "$cache"
}

change_wallpaper() {
    local current="" candidates pick

    if [[ -f "$cache" ]]; then
        current="$(<"$cache")"
    fi

    # Never pick the same wallpaper twice in a row.
    if [[ -n "$current" ]]; then
        candidates="$(list_wallpapers | grep -vxF -- "$current" || true)"
    else
        candidates="$(list_wallpapers)"
    fi

    # If the current wallpaper is the only file, allow it again.
    [[ -z "$candidates" ]] && candidates="$(list_wallpapers)"

    if [[ -z "$candidates" ]]; then
        notify "No wallpapers found in $dir"
        return 1
    fi

    if command -v shuf >/dev/null 2>&1; then
        pick="$(printf '%s\n' "$candidates" | shuf -n 1)"
    else
        pick="$(printf '%s\n' "$candidates" | sort -R | head -n 1)"
    fi

    [[ -f "$pick" ]] || { notify "Not a file: $pick"; return 1; }

    apply_wallpaper "$pick"
}

case "${1:-}" in
    --loop)
        # Allow only one rotation loop per session, even after a config reload.
        exec 9>"${XDG_RUNTIME_DIR:-/tmp}/random-wallpaper.loop.lock"
        flock -n 9 || exit 0

        # Interruptible sleep so the loop stops promptly on logout/reload.
        sleep_pid=""
        trap '[[ -n "$sleep_pid" ]] && kill "$sleep_pid" 2>/dev/null; exit 0' INT TERM

        while true; do
            change_wallpaper || true
            sleep "$interval" 9>&- &
            sleep_pid=$!
            wait "$sleep_pid" || true
            sleep_pid=""
        done
        ;;
    "")
        if change_wallpaper; then
            notify "Wallpaper: $(basename "$(cat "$cache")")"
        fi
        ;;
    *)
        echo "Usage: $0 [--loop]" >&2
        exit 2
        ;;
esac
