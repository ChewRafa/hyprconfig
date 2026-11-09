#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
#
# Copy this repository's config/ tree into ~/.config, backing up existing
# files first. Placeholder paths such as /home/user are replaced with the
# current user's home directory.

set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
SRC_DIR="$REPO_DIR/config"
EXTRAS_DIR="$REPO_DIR/extras/quickshell"
DEST_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
BACKUP_ROOT="$HOME/.config-backups"
BACKUP_DIR="$BACKUP_ROOT/$(date +%Y-%m-%d_%H-%M-%S)"

DRY_RUN=0
DO_BACKUP=1
WITH_EXTRAS=0
RELOAD=0

usage() {
    cat <<'EOF'
Usage: ./install.sh [options]

Options:
  --dry-run       Show what would be installed without changing anything.
  --no-backup     Do not back up existing files (destructive; use with care).
  --with-extras   Also install extras/quickshell into ~/.config/quickshell.
  --reload        Run `hyprctl reload` after installing if Hyprland is running.
  -h, --help      Show this help.

Existing files are backed up to:
  ~/.config-backups/YYYY-MM-DD_HH-MM-SS/
EOF
}

log()  { printf '[install] %s\n' "$*"; }
warn() { printf '[install] warning: %s\n' "$*" >&2; }
die()  { printf '[install] error: %s\n' "$*" >&2; exit 1; }

while (($#)); do
    case "$1" in
        --dry-run)     DRY_RUN=1 ;;
        --no-backup)   DO_BACKUP=0 ;;
        --with-extras) WITH_EXTRAS=1 ;;
        --reload)      RELOAD=1 ;;
        -h|--help)     usage; exit 0 ;;
        *)             die "unknown option: $1 (try --help)" ;;
    esac
    shift
done

[[ $EUID -ne 0 ]] || die "Do not run this script as root; run it as your user."
[[ -d "$SRC_DIR" ]] || die "config directory not found: $SRC_DIR"
command -v install >/dev/null 2>&1 || die "install(1) is required"

escape_sed() {
    printf '%s' "$1" | sed 's/[&|\\]/\\&/g'
}
HOME_ESC="$(escape_sed "$HOME")"

backup_existing() {
    local rel="$1"
    local dest="$DEST_DIR/$rel"

    [[ -e "$dest" || -L "$dest" ]] || return 0

    if [[ $DO_BACKUP -eq 1 ]]; then
        mkdir -p "$BACKUP_DIR/$(dirname -- "$rel")"
        mv -- "$dest" "$BACKUP_DIR/$rel"
    else
        warn "removing existing $rel (--no-backup)"
        rm -rf -- "$dest"
    fi
}

install_file() {
    local src="$1"
    local rel="$2"
    local dest="$DEST_DIR/$rel"

    if [[ -e "$dest" || -L "$dest" ]]; then
        if [[ $DO_BACKUP -eq 1 ]]; then
            log "backup  $rel"
        fi
        [[ $DRY_RUN -eq 0 ]] && backup_existing "$rel"
    fi

    log "install $rel"
    [[ $DRY_RUN -eq 0 ]] || return 0

    mkdir -p "$(dirname -- "$dest")"
    cp -a -- "$src" "$dest"

    # Replace the portable placeholder with the real home directory in text
    # files. Binary files (icons, wallpaper) are left untouched.
    if grep -Iq . "$dest" 2>/dev/null; then
        sed -i "s|/home/user|$HOME_ESC|g" "$dest"
    fi
}

log "source:      $SRC_DIR"
log "destination: $DEST_DIR"
[[ $DRY_RUN -eq 1 ]] && log "dry run: no files will be changed"

while IFS= read -r -d '' src; do
    rel="${src#"$SRC_DIR"/}"
    install_file "$src" "$rel"
done < <(find "$SRC_DIR" -type f -print0 | sort -z)

if [[ $WITH_EXTRAS -eq 1 ]]; then
    if [[ -d "$EXTRAS_DIR" ]]; then
        log "installing optional extras"
        while IFS= read -r -d '' src; do
            rel="${src#"$EXTRAS_DIR"/}"
            install_file "$src" "quickshell/$rel"
        done < <(find "$EXTRAS_DIR" -type f -print0 | sort -z)
    else
        warn "extras directory not found: $EXTRAS_DIR"
    fi
fi

if [[ -f "$REPO_DIR/wallpapers/default.png" ]]; then
    if [[ ! -e "$HOME/Pictures/Wallpapers/default.png" ]]; then
        log "install default wallpaper"
        if [[ $DRY_RUN -eq 0 ]]; then
            mkdir -p "$HOME/Pictures/Wallpapers"
            cp -a -- "$REPO_DIR/wallpapers/default.png" "$HOME/Pictures/Wallpapers/default.png"
        fi
    fi
fi

if [[ $DRY_RUN -eq 0 ]]; then
    find "$DEST_DIR/hypr/scripts" "$DEST_DIR/waybar/scripts" \
        -type f -name '*.sh' -exec chmod +x {} + 2>/dev/null || true
fi

if [[ $RELOAD -eq 1 ]]; then
    if command -v hyprctl >/dev/null 2>&1 && [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
        log "reloading Hyprland"
        [[ $DRY_RUN -eq 0 ]] && hyprctl reload
    else
        warn "Hyprland is not running; log out and select the Hyprland session."
    fi
fi

if [[ $DRY_RUN -eq 0 && $DO_BACKUP -eq 1 && -d "$BACKUP_DIR" ]]; then
    log "backups: $BACKUP_DIR"
fi

log "done"
log "Edit ~/.config/hypr/monitors.conf to match your displays."
log "Add wallpapers to ~/Pictures/Wallpapers."
log "Log out and choose the Hyprland session, or run: hyprctl reload"
