#!/usr/bin/env bash
# Stow driver for this dotfiles repo.
#   ./sync.sh up      link everything (restow; safe to re-run)
#   ./sync.sh down    remove all links, restore real files from the repo
#   ./sync.sh status  show link state
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_PKGS=(niri ghostty fish nvim tmux zellij starship btop fastfetch opencode helix yt-dlp kde)
HOME_PKGS=(git bash npmrc)

stow_config() { stow --dir="$REPO" --target="$HOME/.config" "$@" "${CONFIG_PKGS[@]}"; }
stow_home()   { stow --dir="$REPO" --target="$HOME"        "$@" "${HOME_PKGS[@]}"; }

case "${1:-up}" in
  up)     stow_config --restow; stow_home --restow ;;
  down)   stow_config --delete; stow_home --delete ;;
  status)
    n=$({ find "$HOME/.config" -type l 2>/dev/null; find "$HOME" -maxdepth 1 -type l 2>/dev/null; } |
        while read -r l; do case "$(readlink -f "$l")" in "$REPO"/*) echo x ;; esac; done | wc -l)
    echo "managed links: $n"
    echo "repo files:    $(git -C "$REPO" ls-files | wc -l)"
    git -C "$REPO" status --short --branch | head -20
    ;;
  *) echo "usage: $0 {up|down|status}" >&2; exit 2 ;;
esac
