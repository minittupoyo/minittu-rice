#!/bin/sh
# usage: theme.sh <wallpaper> <light|dark>
set -eu
repo=$(dirname "$(dirname "$(readlink -f "$0")")")
mkdir -p "$HOME/.local/state/minittu-rice" "$HOME/.config/luciole"

matugen image "$1" -m "$2" -t scheme-tonal-spot --source-color-index 0 -c "$repo/matugen/config.toml" -q

gsettings set org.gnome.desktop.interface color-scheme "prefer-$2" 2>/dev/null || true
hyprctl reload >/dev/null 2>&1 || true

# scripts/setup-browser-color.shを実行した場合のみ
helper=/usr/local/bin/minittu-rice-browser-color
if [ -x "$helper" ]; then
    color=$(sed -n 's/.*"primary": *"\(#[0-9a-fA-F]*\)".*/\1/p' "$HOME/.local/state/minittu-rice/colors.json")
    # 起動中でなければ次回の起動時に読み込まれる
    if sudo -n "$helper" "$color" && pgrep -x helium >/dev/null; then
        helium-browser --refresh-platform-policy --no-startup-window >/dev/null 2>&1 &
    fi
fi
