import QtQuick

// 入力欄の見た目。inputにはTextInputを渡す
Rectangle {
    id: root
    required property TextInput input
    property bool busy: false
    readonly property bool focused: input.activeFocus
    readonly property bool plain: input.echoMode === TextInput.Normal

    height: 64
    radius: busy ? 20 : 32
    color: Theme.colors.surfaceContainerHighest
    border.width: focused ? 3 : 0
    border.color: Theme.colors.primary
    Behavior on radius { Spatial {} }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.IBeamCursor
        onClicked: root.input.forceActiveFocus()
    }

    Row {
        id: dots
        anchors.centerIn: parent
        spacing: 4
        visible: !root.plain

        Repeater {
            model: Math.min(root.input.text.length, 16)
            MaterialShape {
                required property int index
                width: 16
                height: 16
                anchors.verticalCenter: parent.verticalCenter
                sides: 3 + index % 4
                amplitude: 0.14
                color: Theme.colors.primary
                scale: 0
                Behavior on scale { Spatial { fast: true } }
                Component.onCompleted: scale = 1
            }
        }
    }

    Label {
        anchors.centerIn: parent
        visible: !root.input.text && !root.focused
        text: "パスワード"
        font.pixelSize: 16
        color: Theme.colors.fgVariant
    }

    Rectangle {
        id: caret
        anchors.verticalCenter: parent.verticalCenter
        // 未入力時は中央、入力中は図形の右
        x: root.input.text ? dots.x + dots.width + 4 : (root.width - width) / 2
        visible: root.focused && !root.busy && !root.plain
        width: 2
        height: 24
        radius: 1
        color: Theme.colors.primary

        SequentialAnimation on opacity {
            running: caret.visible
            loops: Animation.Infinite
            PauseAnimation { duration: 500 }
            PropertyAction { value: 0 }
            PauseAnimation { duration: 500 }
            PropertyAction { value: 1 }
        }
    }
}
