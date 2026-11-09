#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
#
# Install the packages used by this Hyprland setup on Debian 13 (trixie).
# Hyprland itself comes from trixie-backports.

set -euo pipefail

warn() { printf '[deps] warning: %s\n' "$*" >&2; }
log()  { printf '[deps] %s\n' "$*"; }
die()  { printf '[deps] error: %s\n' "$*" >&2; exit 1; }

if [[ $EUID -eq 0 ]]; then
    SUDO=()
else
    command -v sudo >/dev/null 2>&1 || die "sudo is required unless run as root"
    SUDO=(sudo)
fi

if [[ -r /etc/os-release ]]; then
    # shellcheck disable=SC1091
    . /etc/os-release
fi

if [[ "${ID:-}" != "debian" ]]; then
    warn "This script targets Debian. Detected: ${PRETTY_NAME:-unknown}"
fi
if [[ "${VERSION_CODENAME:-}" != "trixie" ]]; then
    warn "Expected Debian 13 (trixie). Backports may be named differently."
fi

log "updating package lists"
"${SUDO[@]}" apt-get update

if ! grep -Rqs 'trixie-backports' /etc/apt/sources.list /etc/apt/sources.list.d/ 2>/dev/null; then
    log "enabling trixie-backports"
    printf 'deb http://deb.debian.org/debian trixie-backports main\n' \
        | "${SUDO[@]}" tee /etc/apt/sources.list.d/debian-backports.list >/dev/null
    "${SUDO[@]}" apt-get update
fi

log "installing Hyprland from trixie-backports"
"${SUDO[@]}" apt-get install -y -t trixie-backports \
    hyprland \
    hyprpaper \
    hyprlock \
    xdg-desktop-portal-hyprland \
    hyprland-guiutils

log "installing desktop tools"
"${SUDO[@]}" apt-get install -y \
    waybar \
    wofi \
    rofi \
    wlogout \
    dunst \
    grim \
    slurp \
    wl-clipboard \
    cliphist \
    playerctl \
    nvtop \
    cava \
    nwg-look \
    kitty \
    alacritty \
    nautilus \
    thunar \
    firefox-esr \
    network-manager-gnome \
    polkit-kde-agent-1 \
    pavucontrol \
    fonts-jetbrains-mono \
    papirus-icon-theme \
    jq \
    curl \
    btop \
    libnotify-bin \
    imagemagick \
    unzip \
    pipewire \
    pipewire-audio \
    wireplumber \
    xdg-desktop-portal-gtk

log "done"
log "Next: ./scripts/install-fonts.sh"
log "Then: ./install.sh"
log "Finally: log out and choose the Hyprland session."
