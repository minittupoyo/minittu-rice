#!/bin/sh
# usage: theme.sh <wallpaper> <light|dark>
set -eu
repo=$(dirname "$(dirname "$(readlink -f "$0")")")
mkdir -p "$HOME/.local/state/minittu-rice"

matugen image "$1" -m "$2" -t scheme-tonal-spot --source-color-index 0 -c "$repo/matugen/config.toml" -q

gsettings set org.gnome.desktop.interface color-scheme "prefer-$2" 2>/dev/null || true
pkill -USR1 -x kitty || true
hyprctl reload >/dev/null 2>&1 || true
