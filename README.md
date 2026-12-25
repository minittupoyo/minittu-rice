# minittu-rice

Hyprland + Quickshellの設定。

## 導入

必要なパッケージは[packages.txt](packages.txt)にまとめている。

```sh
sed 's/ *#.*//' packages.txt | sudo pacman -S --needed -
./install.sh
```

既存の`~/.config/hypr`、`~/.config/quickshell`、`~/.config/fontconfig/fonts.conf`は`~/.config/minittu-rice-backup-*`に退避される。反映には再ログインが必要。

## カーソル

カーソルテーマは[Natsume Iroha's Pixel Cursors](https://ko-fi.com/s/1a0218bba9)(乱涂乱画BEN作)。再配布できないため同梱していない。配布形式はWindows用の`.ani`なので、XCursorに変換して`~/.local/share/icons/Natsume-Iroha`に置く。

## キーバインド

| キー | 動作 |
| --- | --- |
| Super+Space | ランチャー |
| Super+N | クイック設定と通知 |
| Super+W | 壁紙 |
| Super+M | 電源メニュー |
| Super+L | ロック |
| Super+Shift+V | クリップボード履歴 |
| Print / Shift+Print | 範囲 / 画面のスクリーンショット |

オーディオ設定(アプリごとの音量と出力先、入出力、デバイスのプロファイル)は、バーの音量アイコンを右クリックするか、クイック設定から開く。

## ドック

ウィンドウのないワークスペースでは常に表示し、それ以外では画面下端の中央にカーソルを当てると表示する。

| 操作 | 動作 |
| --- | --- |
| 左クリック | 起動、またはウィンドウの切り替え |
| 中クリック | 新しく開く |
| 右クリック | ウィンドウの一覧、固定、閉じる |
| ドラッグ | 固定したアプリの並べ替え |

## 壁紙

壁紙は`~/Pictures/Wallpapers`に置く。

ターミナル(kitty、Alacritty)の配色は、ライト/ダークに関係なく[Catppuccin Mocha](https://github.com/catppuccin/catppuccin)。

## ロック画面が落ちた場合

Ctrl+Alt+F3でTTYにログインして実行し、元の画面に戻ってパスワードを入力する。

```sh
hyprctl --instance 0 dispatch 'hl.dsp.exec_cmd("qs -d")'
sleep 2
hyprctl --instance 0 dispatch 'hl.dsp.exec_cmd("qs ipc call lock lock")'
```

## ブラウザのテーマ色

HeliumとChromiumのテーマ色を壁紙の配色に合わせる場合は、次を実行する。色の値だけを`/etc/chromium/policies/managed`に書き込むスクリプトと、それをパスワードなしで実行するためのsudoの設定が追加される。適用中は、ブラウザの設定からテーマ色を変えられない。

```sh
sudo scripts/setup-browser-color.sh
```

元に戻すには次を実行する。

```sh
sudo rm /usr/local/bin/minittu-rice-browser-color /etc/sudoers.d/minittu-rice-browser-color /etc/chromium/policies/managed/minittu-rice.json
```

## フォント

`fontconfig/fonts.conf`で、ロケールが`en_US`でも日本語が日本語の字形で表示されるようにしている。

## ライセンス

[MIT](LICENSE)。`fonts/`のGoogle Sans Flexは[SIL OFL 1.1](fonts/google-sans-flex/OFL.txt)。`wallpapers/`の写真は[Yue Ma](https://unsplash.com/photos/PaYPQWQV6B8)撮影で、[Unsplash License](https://unsplash.com/license)に従う。
