import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Polkit
import qs.common

Scope {
    id: root
    PolkitAgent { id: agent }

    // 閉じる動きが終わるまで残す
    property bool alive: false
    readonly property bool open: agent.isActive
    onOpenChanged: if (open) alive = true

    LazyLoader {
        active: root.open || root.alive

        PanelWindow {
            id: window
            readonly property var flow: agent.flow
            property bool entered: false
            readonly property bool shown: entered && root.open
            // 終了後も消えるまで内容を保持する
            property string message
            property string actionId
            function keep() {
                if (!flow) return
                message = flow.message
                actionId = flow.actionId
            }
            onFlowChanged: keep()
            Component.onCompleted: { keep(); entered = true }
            Timer { running: !root.open; interval: 250; onTriggered: root.alive = false }

            screen: Globals.focusedScreen()
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: Qt.rgba(0, 0, 0, shown ? 0.35 : 0)
            Behavior on color { ColorAnimation { duration: 200 } }
            mask: root.open ? null : none
            Region { id: none }
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "rice-polkit"
            WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

            Rectangle {
                anchors.centerIn: parent
                width: 420
                height: column.implicitHeight + 48
                radius: 36
                color: Theme.colors.surfaceContainerHigh
                opacity: window.shown ? 1 : 0
                scale: window.shown ? 1 : 0.85
                Behavior on opacity { NumberAnimation { duration: 150 } }
                Behavior on scale { Spatial { fast: true } }

                Column {
                    id: column
                    anchors.centerIn: parent
                    width: parent.width - 48
                    spacing: 12

                    MaterialShape {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 72
                        height: 72
                        color: Theme.colors.primaryContainer
                        Icon { anchors.centerIn: parent; text: "shield_lock"; filled: true; size: 36; color: Theme.colors.primaryContainerFg }
                    }
                    Label { width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap; text: window.message }
                    Label { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: window.actionId; font.pixelSize: 11; color: Theme.colors.outline }

                    PasswordField {
                        width: parent.width
                        input: input
                        busy: !(window.flow?.isResponseRequired ?? false)

                        TextInput {
                            id: input
                            anchors.fill: parent
                            anchors.margins: 24
                            focus: true
                            clip: true
                            // パスワードは図形で表示し、文字は見せない
                            opacity: window.flow?.responseVisible ? 1 : 0
                            echoMode: window.flow?.responseVisible ? TextInput.Normal : TextInput.Password
                            inputMethodHints: Qt.ImhSensitiveData
                            horizontalAlignment: TextInput.AlignHCenter
                            color: Theme.colors.fg
                            font.pixelSize: 16
                            onAccepted: {
                                window.flow?.submit(text)
                                text = ""
                            }
                            Keys.onEscapePressed: window.flow?.cancelAuthenticationRequest()
                        }
                    }

                    Label {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        visible: !!text
                        text: window.flow?.supplementaryMessage || (window.flow?.failed ? "認証に失敗しました" : "")
                        color: Theme.colors.error
                    }
                    Label { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: "Enterで認証 / Escでキャンセル"; font.pixelSize: 11; color: Theme.colors.fgVariant }
                }
            }
        }
    }
}
