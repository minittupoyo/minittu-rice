import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pam
import qs.common

Scope {
    id: root
    property string password: ""
    property string message: ""
    property string lastMessage: ""
    // 解除の動きを見せてからロックを外す
    property bool unlocking: false
    signal failed()
    onMessageChanged: if (message) lastMessage = message

    Timer {
        id: release
        interval: 250
        onTriggered: {
            Globals.locked = false
            root.unlocking = false
        }
    }

    function submit() {
        if (!password || pam.active || unlocking) return
        message = ""
        pam.start()
    }

    IpcHandler {
        target: "lock"
        function lock(): void {
            release.stop()
            root.unlocking = false
            Globals.panel = ""
            Globals.locked = true
        }
    }

    PamContext {
        id: pam
        config: "login"
        onResponseRequiredChanged: if (responseRequired) respond(root.password)
        onCompleted: result => {
            root.password = ""
            if (result === PamResult.Success) {
                root.unlocking = true
                release.start()
            } else {
                root.message = "認証に失敗しました"
                root.failed()
            }
        }
    }

    WlSessionLock {
        locked: Globals.locked

        WlSessionLockSurface {
            id: surface
            color: Theme.colors.surfaceContainer
            property bool entered: false
            readonly property bool shown: entered && !root.unlocking
            Component.onCompleted: entered = true

            Image {
                anchors.fill: parent
                opacity: surface.shown ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 250 } }
                source: Globals.wallpaper ? "file://" + Globals.wallpaper : ""
                fillMode: Image.PreserveAspectCrop
                layer.enabled: true
                layer.effect: MultiEffect { blurEnabled: true; blur: 1; blurMax: 48; autoPaddingEnabled: false }
            }

            SystemClock { id: clock; precision: SystemClock.Minutes }

            Column {
                anchors.centerIn: parent
                spacing: 24
                opacity: surface.shown ? 1 : 0
                scale: surface.shown ? 1 : root.unlocking ? 1.1 : 0.85
                Behavior on opacity { NumberAnimation { duration: 200 } }
                Behavior on scale { Spatial { fast: true } }

                Item {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 360
                    height: 360

                    MaterialShape {
                        anchors.fill: parent
                        sides: 12
                        amplitude: pam.active ? 0.12 : 0.05
                        color: Theme.colors.primaryContainer
                        rotation: root.password.length * 15
                        Behavior on rotation { Spatial {} }
                    }
                    Column {
                        anchors.centerIn: parent
                        spacing: -36
                        Repeater {
                            model: ["HH", "mm"]
                            Label {
                                required property string modelData
                                required property int index
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: Qt.formatDateTime(clock.date, modelData)
                                font.pixelSize: 128
                                font.variableAxes: Theme.rounded
                                font.weight: Font.Bold
                                color: index ? Theme.colors.tertiary : Theme.colors.primaryContainerFg
                            }
                        }
                    }
                }

                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: date.implicitWidth + 40
                    height: 40
                    radius: 20
                    color: Theme.colors.tertiaryContainer
                    Label { id: date; anchors.centerIn: parent; text: clock.date.toLocaleDateString(Qt.locale("ja_JP"), "M月d日(ddd)"); font.pixelSize: 16; font.weight: Font.Medium; color: Theme.colors.tertiaryContainerFg }
                }

                MediaCard {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 360
                }

                PasswordField {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 360
                    input: input
                    busy: pam.active
                    color: Theme.colors.surfaceContainerHigh

                    transform: Translate { id: shift }
                    Connections {
                        target: root
                        function onFailed() { shake.restart() }
                    }
                    SequentialAnimation {
                        id: shake
                        NumberAnimation { target: shift; property: "x"; to: -16; duration: 50 }
                        NumberAnimation { target: shift; property: "x"; to: 12; duration: 70 }
                        NumberAnimation { target: shift; property: "x"; to: -8; duration: 70 }
                        NumberAnimation { target: shift; property: "x"; to: 0; duration: 60 }
                    }

                    TextInput {
                        id: input
                        anchors.fill: parent
                        opacity: 0
                        focus: true
                        echoMode: TextInput.Password
                        inputMethodHints: Qt.ImhSensitiveData
                        readOnly: pam.active
                        text: root.password
                        onTextEdited: root.password = text
                        onAccepted: root.submit()
                        Keys.onEscapePressed: root.password = ""
                    }
                }

                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: error.implicitWidth + 32
                    height: 36
                    radius: 18
                    opacity: root.message ? 1 : 0
                    scale: root.message ? 1 : 0.8
                    Behavior on opacity { NumberAnimation { duration: 180 } }
                    Behavior on scale { Spatial { fast: true } }
                    color: Theme.colors.errorContainer
                    Label { id: error; anchors.centerIn: parent; text: root.lastMessage; color: Theme.colors.errorContainerFg; font.weight: Font.Medium }
                }
            }
        }
    }
}
