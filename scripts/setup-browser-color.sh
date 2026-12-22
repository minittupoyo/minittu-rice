#!/bin/sh
# 使い方: sudo scripts/setup-browser-color.sh
set -eu
user=${SUDO_USER:?sudoで実行してください}
repo=$(dirname "$(dirname "$(readlink -f "$0")")")
helper=/usr/local/bin/minittu-rice-browser-color

# 利用者が書き換えられないようにコピーする
install -D -o root -g root -m 755 "$repo/scripts/browser-color" "$helper"

rule=$(mktemp)
trap 'rm -f "$rule"' EXIT
printf '%s ALL=(root) NOPASSWD: %s\n' "$user" "$helper" > "$rule"
visudo -cqf "$rule"
install -o root -g root -m 440 "$rule" /etc/sudoers.d/minittu-rice-browser-color

echo "設定しました。次に壁紙かダークモードを切り替えると反映されます。"
