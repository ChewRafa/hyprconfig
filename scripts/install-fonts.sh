#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
#
# Install the Nerd Fonts used by the configuration:
#   - JetBrainsMono Nerd Font (terminals, Waybar, rofi, hyprlock)
#   - BlexMono Nerd Font      (Alacritty; shipped in IBMPlexMono.zip)
#   - Symbols Nerd Font       (icon fallback)

set -euo pipefail

FONT_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/fonts"
TMP_DIR="$(mktemp -d)"

cleanup() { rm -rf -- "$TMP_DIR"; }
trap cleanup EXIT

log() { printf '[fonts] %s\n' "$*"; }
die() { printf '[fonts] error: %s\n' "$*" >&2; exit 1; }

command -v curl >/dev/null 2>&1 || die "curl is required"
command -v unzip >/dev/null 2>&1 || die "unzip is required (sudo apt install unzip)"

mkdir -p "$FONT_DIR"

urls=(
    "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip"
    "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/IBMPlexMono.zip"
    "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/NerdFontsSymbolsOnly.zip"
)

for url in "${urls[@]}"; do
    archive="$TMP_DIR/$(basename "$url")"
    log "downloading $(basename "$url")"
    curl -fL --retry 3 --retry-delay 2 -o "$archive" "$url"
    log "installing $(basename "$url")"
    unzip -oq "$archive" -d "$FONT_DIR"
done

if command -v fc-cache >/dev/null 2>&1; then
    log "refreshing font cache"
    fc-cache -fv "$FONT_DIR" >/dev/null
else
    printf '[fonts] warning: fc-cache not found; run it manually after installing fontconfig\n' >&2
fi

log "fonts installed in $FONT_DIR"
