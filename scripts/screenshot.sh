#!/bin/sh
# usage: screenshot.sh <region|screen>
set -eu
dir="$HOME/Pictures/Screenshots"
file="$dir/$(date +%Y%m%d-%H%M%S).png"
mkdir -p "$dir"

case "$1" in
    region) area=$(slurp) || exit 0; grim -g "$area" "$file" ;;
    screen) grim -o "$(hyprctl activeworkspace | sed -n '1s/.* on monitor \(.*\):$/\1/p')" "$file" ;;
esac

wl-copy --type image/png < "$file"
busctl --user call org.freedesktop.Notifications /org/freedesktop/Notifications org.freedesktop.Notifications Notify \
    'susssasa{sv}i' screenshot 0 "$file" "スクリーンショット" "$file" 0 0 -1 >/dev/null
