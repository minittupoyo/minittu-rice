import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Notifications

Rectangle {
    id: card
    required property var notification
    readonly property bool hovered: hover.hovered
    readonly property bool critical: notification?.urgency === NotificationUrgency.Critical
    readonly property color fg: critical ? Theme.colors.errorContainerFg : Theme.colors.fg

    readonly property string picture: {
        if (!notification) return ""
        if (notification.image) return notification.image
        const icon = notification.appIcon
        if (!icon) return ""
        if (icon.startsWith("/")) return "file://" + icon
        return icon.startsWith("file:") ? icon : Quickshell.iconPath(icon, true)
    }

    implicitHeight: Math.max(layout.implicitHeight, 44) + 28
    radius: 28
    color: critical ? Theme.colors.errorContainer : Theme.colors.surfaceContainerHigh

    // 消える動きの間も内容を保持する
    RetainableLock { object: card.notification; locked: true }

    HoverHandler { id: hover }

    MouseArea {
        anchors.fill: parent
        onClicked: {
            const action = card.notification.actions.find(a => a.identifier === "default")
            if (action) action.invoke()
            else card.notification.dismiss()
        }
    }

    RowLayout {
        id: layout
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 14 }
        spacing: 12

        Item {
            Layout.alignment: Qt.AlignTop
            implicitWidth: 44
            implicitHeight: 44

            MaterialShape {
                anchors.fill: parent
                sides: 7
                color: card.critical ? Theme.colors.error : Theme.colors.tertiaryContainer
            }
            IconImage {
                anchors.centerIn: parent
                visible: !!card.picture
                implicitSize: 26
                source: card.picture
            }
            Icon {
                anchors.centerIn: parent
                visible: !card.picture
                text: card.critical ? "priority_high" : "notifications"
                color: card.critical ? Theme.colors.errorFg : Theme.colors.tertiaryContainerFg
                filled: true
                size: 22
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            RowLayout {
                Label {
                    Layout.fillWidth: true
                    text: card.notification?.summary ?? ""
                    color: card.fg
                    font.weight: Font.Medium
                }
                IconButton {
                    icon: "close"
                    size: 16
                    implicitWidth: 24
                    implicitHeight: 24
                    foreground: card.fg
                    onClicked: card.notification.dismiss()
                }
            }
            Label {
                Layout.fillWidth: true
                visible: !!text
                text: card.notification?.body ?? ""
                wrapMode: Text.Wrap
                maximumLineCount: 4
                color: card.critical ? card.fg : Theme.colors.fgVariant
                font.pixelSize: 13
            }
            Flow {
                Layout.fillWidth: true
                Layout.topMargin: 6
                spacing: 4
                visible: actions.count > 0
                Repeater {
                    id: actions
                    model: card.notification?.actions.filter(a => a.identifier !== "default") ?? []

                    Rectangle {
                        id: action
                        required property var modelData
                        width: actionText.implicitWidth + 32
                        height: 32
                        radius: press.pressed ? 8 : 16
                        color: Theme.colors.primary
                        Behavior on radius { Spatial { fast: true } }
                        Label { id: actionText; anchors.centerIn: parent; text: action.modelData.text; color: Theme.colors.primaryFg; font.weight: Font.Medium }
                        MouseArea { id: press; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: action.modelData.invoke() }
                    }
                }
            }
        }
    }
}
