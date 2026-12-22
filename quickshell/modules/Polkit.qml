import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Polkit
import qs.common

Scope {
    PolkitAgent { id: agent }

    LazyLoader {
        active: agent.isActive

        PanelWindow {
            id: window
            readonly property var flow: agent.flow

            screen: Globals.focusedScreen()
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: Qt.rgba(0, 0, 0, 0.35)
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "rice-polkit"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

            Rectangle {
                anchors.centerIn: parent
                width: 420
                height: column.implicitHeight + 48
                radius: 36
                color: Theme.colors.surfaceContainerHigh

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
                    Label { width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap; text: window.flow?.message ?? "" }
                    Label { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: window.flow?.actionId ?? ""; font.pixelSize: 11; color: Theme.colors.outline }

                    Rectangle {
                        width: parent.width
                        height: 56
                        radius: 28
                        color: Theme.colors.surfaceContainerHighest

                        TextInput {
                            id: input
                            anchors.fill: parent
                            anchors.margins: 18
                            focus: true
                            clip: true
                            color: Theme.colors.fg
                            echoMode: window.flow?.responseVisible ? TextInput.Normal : TextInput.Password
                            onAccepted: {
                                window.flow.submit(text)
                                text = ""
                            }
                            Keys.onEscapePressed: window.flow.cancelAuthenticationRequest()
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
