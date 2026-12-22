import QtQuick

Item {
    id: root
    property real value: 0
    property string icon: ""
    property int trackHeight: 40
    // 中央を基準に塗る
    property bool centered: false
    // ホイールやキーでの変化はなめらかに追従させ、ドラッグ中は即時に反映する
    property real position: value
    Behavior on position { enabled: !area.pressed; NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
    readonly property real clamped: Math.max(0, Math.min(1, position))
    readonly property real handleX: clamped * (width - 4)
    signal moved(real value)

    implicitHeight: trackHeight + 12

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: Math.max(0, root.handleX - 6)
        height: root.trackHeight
        topLeftRadius: height * 0.3
        bottomLeftRadius: height * 0.3
        topRightRadius: 3
        bottomRightRadius: 3
        color: root.centered ? Theme.colors.secondaryContainer : Theme.colors.primary

        Icon {
            anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
            visible: parent.width > 40
            text: root.icon
            size: 20
            color: Theme.colors.primaryFg
        }
    }

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        x: root.handleX + 10
        width: Math.max(0, root.width - x)
        height: root.trackHeight
        topLeftRadius: 3
        bottomLeftRadius: 3
        topRightRadius: height * 0.3
        bottomRightRadius: height * 0.3
        color: Theme.colors.secondaryContainer
    }

    Rectangle {
        visible: root.centered
        anchors.verticalCenter: parent.verticalCenter
        x: Math.min(root.width / 2, root.handleX + 2)
        width: Math.abs(root.handleX + 2 - root.width / 2)
        height: root.trackHeight
        color: Theme.colors.primary
    }

    Rectangle {
        x: root.handleX + (4 - width) / 2
        width: area.pressed ? 2 : 4
        height: parent.height
        radius: width / 2
        color: Theme.colors.primary
    }

    MouseArea {
        id: area
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        function update(x) { root.moved(Math.min(1, Math.max(0, x / width))) }
        onPressed: mouse => update(mouse.x)
        onPositionChanged: mouse => update(mouse.x)
        onWheel: wheel => root.moved(Math.min(1, Math.max(0, root.value + (wheel.angleDelta.y > 0 ? 0.05 : -0.05))))
    }
}
