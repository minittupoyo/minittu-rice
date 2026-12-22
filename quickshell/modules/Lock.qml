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

    function submit() {
        if (!password || pam.active) return
        message = ""
        pam.start()
    }

    IpcHandler {
        target: "lock"
        function lock(): void {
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
            if (result === PamResult.Success) Globals.locked = false
            else root.message = "認証に失敗しました"
        }
    }

    WlSessionLock {
        locked: Globals.locked

        WlSessionLockSurface {
            color: Theme.colors.surfaceContainer

            Image {
                anchors.fill: parent
                source: Globals.wallpaper ? "file://" + Globals.wallpaper : ""
                fillMode: Image.PreserveAspectCrop
                layer.enabled: true
                layer.effect: MultiEffect { blurEnabled: true; blur: 1; blurMax: 48; autoPaddingEnabled: false }
            }

            SystemClock { id: clock; precision: SystemClock.Minutes }

            Column {
                anchors.centerIn: parent
                spacing: 24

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

                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 360
                    height: 64
                    radius: pam.active ? 20 : 32
                    color: Theme.colors.surfaceContainerHigh
                    Behavior on radius { Spatial {} }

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
                    Row {
                        anchors.centerIn: parent
                        spacing: 4
                        Repeater {
                            model: Math.min(root.password.length, 16)
                            MaterialShape {
                                required property int index
                                width: 16
                                height: 16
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
                        visible: !root.password
                        text: "パスワード"
                        font.pixelSize: 16
                        color: Theme.colors.fgVariant
                    }
                }

                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: error.implicitWidth + 32
                    height: 36
                    radius: 18
                    opacity: root.message ? 1 : 0
                    color: Theme.colors.errorContainer
                    Label { id: error; anchors.centerIn: parent; text: root.message; color: Theme.colors.errorContainerFg; font.weight: Font.Medium }
                }
            }
        }
    }
}
