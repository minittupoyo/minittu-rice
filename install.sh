#!/bin/sh
set -eu
repo="$HOME/minittu-rice"
state="$HOME/.local/state/minittu-rice"
walls="$HOME/Pictures/Wallpapers"
backup="$HOME/.config/minittu-rice-backup-$(date +%Y%m%d-%H%M%S)"
default=yue-ma-PaYPQWQV6B8-unsplash.jpg

mkdir -p "$state" "$walls" "$HOME/.config/kitty" "$HOME/.local/share/fonts/google-sans-flex"
cp "$repo/fonts/google-sans-flex/"* "$HOME/.local/share/fonts/google-sans-flex/"
fc-cache "$HOME/.local/share/fonts"
cp "$repo/wallpapers/"* "$walls/"

if [ ! -f "$state/state.json" ]; then
    wall="$walls/$default"
    printf '{"wallpaper":"%s","mode":"light"}\n' "$wall" > "$state/state.json"
fi

# テンプレートの追加に追従するため毎回生成し直す
wall=$(sed -n 's/.*"wallpaper": *"\([^"]*\)".*/\1/p' "$state/state.json")
mode=$(sed -n 's/.*"mode": *"\([^"]*\)".*/\1/p' "$state/state.json")
"$repo/scripts/theme.sh" "$wall" "${mode:-light}"

kitty="$HOME/.config/kitty/kitty.conf"
touch "$kitty"
sed -i '\|^include ~/.local/state/minittu-rice/kitty.conf$|d' "$kitty"
grep -q kitty-mocha "$kitty" || printf '\ninclude ~/minittu-rice/terminal/kitty-mocha.conf\n' >> "$kitty"

alacritty="$HOME/.config/alacritty/alacritty.toml"
mkdir -p "${alacritty%/*}"
touch "$alacritty"
# importはトップレベルに置く必要があるため先頭に追加する
if ! grep -q alacritty-mocha "$alacritty"; then
    printf 'general.import = ["~/minittu-rice/terminal/alacritty-mocha.toml"]\n%s\n' "$(cat "$alacritty")" > "$alacritty.tmp"
    cat "$alacritty.tmp" > "$alacritty"
    rm "$alacritty.tmp"
fi

mkdir -p "$HOME/.config/fontconfig"
for name in hypr quickshell fontconfig/fonts.conf; do
    target="$HOME/.config/$name"
    if [ -e "$target" ] && [ ! -L "$target" ]; then
        mkdir -p "$backup"
        mv "$target" "$backup/"
    fi
    ln -sfn "$repo/$name" "$target"
done
