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

    // 最後の1件が消える動きを待ってから閉じる
    property bool alive: false
    onPopupsChanged: if (popups.length > 0) alive = true
    Timer { running: root.alive && root.popups.length === 0; interval: 300; onTriggered: root.alive = false }

    LazyLoader {
        active: root.alive && Globals.panel !== "control"

        PanelWindow {
            screen: root.screen
            anchors { top: true; bottom: true; right: true }
            margins { top: Theme.barMargin; right: 12 }
            implicitWidth: 380
            color: "transparent"
            mask: Region { item: hit }
            exclusionMode: ExclusionMode.Normal
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "rice-notification"

            Item { id: hit; width: parent.width; height: Math.min(parent.height, column.contentHeight) }

            CardList {
                id: column
                anchors.fill: parent
                spacing: 6
                model: ScriptModel { values: root.popups }

                delegate: NotificationCard {
                    id: popup
                    required property var modelData
                    notification: modelData
                    width: column.width

                    Timer {
                        running: !popup.hovered && popup.notification.urgency !== NotificationUrgency.Critical && root.popups.includes(popup.notification)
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
