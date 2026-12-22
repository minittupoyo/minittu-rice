import QtQuick
import Quickshell.Widgets

// ジャケットが読めない場合は非表示
ClippingRectangle {
    id: root
    property url source
    readonly property bool available: image.status === Image.Ready

    visible: available
    opacity: available ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: 250 } }
    color: "transparent"

    Image {
        id: image
        anchors.fill: parent
        source: root.source
        sourceSize: Qt.size(128, 128)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }
}
