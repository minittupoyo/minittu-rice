import QtQuick
import Quickshell
import qs.common

Panel {
    name: "session"
    panelWidth: 32 + 4 * 104 + 136 + 4 * 6

    content: Component {
        Row {
            id: view
            spacing: 6
            focus: true
            property int current: 0
            property int armed: -1

            readonly property var actions: [
                { icon: "lock", label: "ロック", run: () => Globals.locked = true },
                { icon: "bedtime", label: "サスペンド", run: () => { Globals.locked = true; Quickshell.execDetached(["systemctl", "suspend"]) } },
                { icon: "logout", label: "ログアウト", confirm: true, run: () => Quickshell.execDetached(["hyprctl", "dispatch", "hl.dsp.exit()"]) },
                { icon: "restart_alt", label: "再起動", confirm: true, run: () => Quickshell.execDetached(["systemctl", "reboot"]) },
                { icon: "power_settings_new", label: "電源オフ", confirm: true, run: () => Quickshell.execDetached(["systemctl", "poweroff"]) }
            ]

            function trigger(i) {
                if (actions[i].confirm && armed !== i) {
                    armed = i
                    return
                }
                Globals.panel = ""
                actions[i].run()
            }

            onCurrentChanged: armed = -1
            Keys.onLeftPressed: current = (current + 4) % 5
            Keys.onRightPressed: current = (current + 1) % 5
            Keys.onTabPressed: current = (current + 1) % 5
            Keys.onReturnPressed: trigger(current)
            Keys.onEnterPressed: trigger(current)

            Repeater {
                model: view.actions

                Rectangle {
                    id: button
                    required property var modelData
                    required property int index
                    readonly property bool selected: view.current === index
                    readonly property bool armed: view.armed === index
                    readonly property color fg: armed ? Theme.colors.errorFg
                        : selected ? Theme.colors.primaryFg : Theme.colors.secondaryContainerFg

                    // 選択中のボタンだけ幅が広がる
                    width: selected ? 136 : 104
                    height: 128
                    radius: press.pressed ? 16 : selected ? 36 : 52
                    color: armed ? Theme.colors.error : selected ? Theme.colors.primary : Theme.colors.secondaryContainer
                    Behavior on width { Spatial { fast: true } }
                    Behavior on radius { Spatial { fast: true } }
                    Behavior on color { Effects {} }

                    Column {
                        anchors.centerIn: parent
                        spacing: 8
                        Icon { anchors.horizontalCenter: parent.horizontalCenter; text: button.modelData.icon; size: 36; color: button.fg; filled: button.selected }
                        Label { anchors.horizontalCenter: parent.horizontalCenter; text: button.armed ? "もう一度" : button.modelData.label; color: button.fg; font.pixelSize: 13; font.weight: Font.Medium }
                    }
                    MouseArea {
                        id: press
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onPositionChanged: view.current = button.index
                        onClicked: view.trigger(button.index)
                    }
                }
            }
        }
    }
}
