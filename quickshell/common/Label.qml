import QtQuick

Text {
    // 距離場描画は可変フォントの重なった輪郭が崩れる
    renderType: Text.NativeRendering
    color: Theme.colors.fg
    font.family: Theme.fontFamily
    font.pixelSize: Theme.fontSize
    textFormat: Text.PlainText
    elide: Text.ElideRight
    verticalAlignment: Text.AlignVCenter
}
