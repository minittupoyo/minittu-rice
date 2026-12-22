import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications
import qs.common

Scope {
    id: root
    property var popups: []
    property var screen: null

    function remove(n) { popups = popups.filter(p => p !== n) }

    Connections {
        target: Notifications
        function onReceived(n) {
            n.closed.connect(() => root.remove(n))
            const critical = n.urgency === NotificationUrgency.Critical
            if ((Globals.dnd && !critical) || Globals.locked) {
                if (n.transient) n.expire()
                return
            }
            if (root.popups.length === 0) root.screen = Globals.focusedScreen()
            root.popups = [n, ...root.popups].slice(0, 5)
        }
    }

    LazyLoader {
        active: root.popups.length > 0 && Globals.panel !== "control"

        PanelWindow {
            screen: root.screen
            anchors { top: true; right: true }
            margins { top: Theme.barMargin; right: 12 }
            implicitWidth: 380
            implicitHeight: column.implicitHeight
            color: "transparent"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "rice-notification"

            Column {
                id: column
                width: parent.width
                spacing: 6

                Repeater {
                    model: ScriptModel { values: root.popups }

                    NotificationCard {
                        id: popup
                        required property var modelData
                        notification: modelData
                        width: column.width

                        transform: Translate {
                            id: slide
                            x: 380
                            Behavior on x { Spatial {} }
                            Component.onCompleted: x = 0
                        }

                        Timer {
                            running: !popup.hovered && popup.notification.urgency !== NotificationUrgency.Critical
                            interval: popup.notification.expireTimeout > 0 ? popup.notification.expireTimeout : 5000
                            onTriggered: {
                                const n = popup.notification
                                root.remove(n)
                                if (n.transient) n.expire()
                            }
                        }
                    }
                }
            }
        }
    }
}
