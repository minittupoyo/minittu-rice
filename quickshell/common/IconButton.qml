import QtQuick

Rectangle {
    id: root
    property alias icon: glyph.text
    property alias size: glyph.size
    property color foreground: Theme.colors.fg
    property color background: "transparent"
    property bool filled: false
    property bool square: false
    readonly property alias pressed: area.pressed
    signal clicked(var mouse)
    signal scrolled(int step)

    implicitWidth: 36
    implicitHeight: 36
    radius: area.pressed ? height * 0.22 : square ? height * 0.32 : height / 2
    color: background
    Behavior on radius { Spatial { fast: true } }
    Behavior on color { Effects {} }

    Rectangle {
        anchors.fill: parent
        radius: parent.radius
        color: root.foreground
        opacity: area.pressed ? 0.12 : area.containsMouse ? 0.08 : 0
        Behavior on opacity { NumberAnimation { duration: 150 } }
    }

    Icon {
        id: glyph
        anchors.centerIn: parent
        color: root.foreground
        filled: root.filled
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        onClicked: mouse => root.clicked(mouse)
        onWheel: wheel => root.scrolled(wheel.angleDelta.y > 0 ? 1 : -1)
    }
}
