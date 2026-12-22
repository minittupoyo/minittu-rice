#!/bin/sh
set -eu
repo="$HOME/minittu-rice"
state="$HOME/.local/state/minittu-rice"
walls="$HOME/Pictures/Wallpapers"
backup="$HOME/.config/minittu-rice-backup-$(date +%Y%m%d-%H%M%S)"
default=/usr/share/noctalia/assets/noctalia-wallpaper.png

mkdir -p "$state" "$walls" "$HOME/.config/kitty" "$HOME/.local/share/fonts/google-sans-flex"
cp "$repo/fonts/google-sans-flex/"* "$HOME/.local/share/fonts/google-sans-flex/"
fc-cache "$HOME/.local/share/fonts"
[ -f "$default" ] && cp -n "$default" "$walls/"

if [ ! -f "$state/state.json" ]; then
    wall="$walls/$(basename "$default")"
    [ -f "$wall" ] || { cp /usr/share/hypr/wall2.png "$walls/"; wall="$walls/wall2.png"; }
    printf '{"wallpaper":"%s","mode":"light"}\n' "$wall" > "$state/state.json"
    "$repo/scripts/theme.sh" "$wall" light
fi

kitty="$HOME/.config/kitty/kitty.conf"
grep -qs minittu-rice "$kitty" || printf '\ninclude ~/.local/state/minittu-rice/kitty.conf\n' >> "$kitty"

for name in hypr quickshell; do
    target="$HOME/.config/$name"
    if [ -e "$target" ] && [ ! -L "$target" ]; then
        mkdir -p "$backup"
        mv "$target" "$backup/"
    fi
    ln -sfn "$repo/$name" "$target"
done
