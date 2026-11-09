# Wallpapers

Put your wallpapers in:

```text
~/Pictures/Wallpapers/
```

Supported formats are `jpg`, `jpeg`, `png`, and `webp`.

The repository ships a generated placeholder (`default.png`) so a fresh
install has something to display. Personal wallpapers are intentionally not
committed.

## Usage

- `SUPER + W` opens the rofi wallpaper picker.
- `SUPER + CTRL + W` picks a random wallpaper immediately.
- The background rotates automatically every 300 seconds
  (`random-wallpaper.sh --loop`).

## Why the scripts restart hyprpaper

On Hyprland 0.55.2 with hyprpaper 0.8.4 the `hyprctl hyprpaper` IPC can
deadlock on the second call. The scripts therefore rewrite
`~/.config/hypr/hyprpaper.conf` and restart the daemon instead.
