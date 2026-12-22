import QtQuick

Text {
    renderType: Text.NativeRendering
    property bool filled: false
    property int size: 18

    color: Theme.colors.fg
    font.family: Theme.iconFont
    font.pixelSize: size
    font.variableAxes: ({ "FILL": filled ? 1 : 0 })
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
}
