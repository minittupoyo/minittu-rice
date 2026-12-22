import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Widgets
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import Quickshell.Networking
import qs.common

PanelWindow {
    id: bar

    anchors { top: true; left: true; right: true }
    margins { top: Theme.barMargin; left: Theme.barMargin; right: Theme.barMargin }
    implicitHeight: Theme.barHeight
    color: "transparent"
    mask: Region {
        Region { item: left }
        Region { item: center.present ? center : null }
        Region { item: right }
    }
    WlrLayershell.namespace: "rice-bar"

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var player: Globals.player
    readonly property var device: Networking.devices.values.find(d => d.connected && d.name !== "lo" && !d.name.startsWith("docker")) ?? null

    PwObjectTracker { objects: [bar.sink] }
    SystemClock { id: clock; precision: SystemClock.Minutes }

    // floating toolbar
    component Toolbar: Rectangle {
        default property alias content: row.data
        // 中身が自分で動く場合は二重に追従させない
        property bool animated: false
        implicitWidth: row.implicitWidth + 12
        implicitHeight: Theme.barHeight
        radius: height / 2
        color: Theme.colors.surfaceContainer
        id: toolbar
        Behavior on implicitWidth { enabled: toolbar.animated; Spatial {} }

        RowLayout {
            id: row
            anchors.centerIn: parent
            spacing: 4
        }
    }

    Toolbar {
        id: left
        anchors.left: parent.left

        IconButton {
            icon: "apps"
            square: Globals.panel === "launcher"
            background: Theme.colors.primary
            foreground: Theme.colors.primaryFg
            onClicked: Globals.toggle("launcher", bar.screen)
        }

        Row {
            spacing: 4

            // 番号ごとの枠を常に持ち、幅と拡大率で出し入れする
            Repeater {
                model: Math.max(10, ...Hyprland.workspaces.values.map(w => w.id))

                Rectangle {
                    id: ws
                    required property int index
                    readonly property int number: index + 1
                    readonly property var workspace: Hyprland.workspaces.values.find(w => w.id === number && w.monitor?.name === bar.screen.name) ?? null
                    readonly property bool current: workspace?.active ?? false

                    width: !workspace ? 0 : current ? 56 : 36
                    height: 36
                    visible: width > 0
                    scale: workspace ? 1 : 0
                    opacity: workspace ? 1 : 0
                    radius: press.pressed ? 10 : 18
                    color: current ? Theme.colors.primary
                         : workspace?.urgent ? Theme.colors.error
                         : Theme.colors.secondaryContainer
                    Behavior on width { Spatial { fast: true } }
                    Behavior on scale { Spatial { fast: true } }
                    Behavior on opacity { NumberAnimation { duration: 150 } }
                    Behavior on radius { Spatial { fast: true } }
                    Behavior on color { Effects {} }

                    Label {
                        anchors.centerIn: parent
                        text: ws.number
                        font.pixelSize: 12
                        font.weight: ws.current ? Font.DemiBold : Font.Medium
                        color: ws.current ? Theme.colors.primaryFg
                             : ws.workspace?.urgent ? Theme.colors.errorFg : Theme.colors.secondaryContainerFg
                    }
                    MouseArea {
                        id: press
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Hyprland.dispatch(`hl.dsp.focus({ workspace = ${ws.number} })`)
                    }
                }
            }
        }
    }

    Toolbar {
        id: center
        animated: true
        anchors.horizontalCenter: parent.horizontalCenter
        readonly property bool present: !!bar.player?.trackTitle
        readonly property string track: [bar.player?.trackTitle, bar.player?.trackArtist].filter(Boolean).join(" — ")
        property string shownTrack
        onTrackChanged: if (track) swap.restart()
        visible: opacity > 0
        opacity: present ? 1 : 0
        scale: present ? 1 : 0.6
        Behavior on opacity { NumberAnimation { duration: 200 } }
        Behavior on scale { Spatial { fast: true } }

        AlbumArt {
            implicitWidth: 36
            implicitHeight: 36
            radius: 18
            source: bar.player?.trackArtUrl ?? ""
        }
        IconButton {
            icon: bar.player?.isPlaying ? "pause" : "play_arrow"
            filled: true
            square: bar.player?.isPlaying ?? false
            background: Theme.colors.tertiaryContainer
            foreground: Theme.colors.tertiaryContainerFg
            onClicked: bar.player.togglePlaying()
        }
        Label {
            Layout.maximumWidth: 400
            Layout.leftMargin: 6
            Layout.rightMargin: 12
            id: title
            text: center.shownTrack
            SequentialAnimation {
                id: swap
                NumberAnimation { target: title; property: "opacity"; to: 0; duration: 120 }
                ScriptAction { script: center.shownTrack = center.track }
                NumberAnimation { target: title; property: "opacity"; to: 1; duration: 200 }
            }
            font.weight: Font.Medium
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: Globals.toggle("control", bar.screen)
                onWheel: wheel => {
                    if (wheel.angleDelta.y > 0 && bar.player.canGoPrevious) bar.player.previous()
                    else if (wheel.angleDelta.y < 0 && bar.player.canGoNext) bar.player.next()
                }
            }
        }
    }

    Toolbar {
        id: right
        anchors.right: parent.right

        Rectangle {
            implicitWidth: trayRow.implicitWidth + 8
            implicitHeight: 36
            radius: 18
            visible: SystemTray.items.values.length > 0
            color: Theme.colors.surfaceContainerHighest

            PopRow {
                id: trayRow
                anchors.centerIn: parent
                model: ScriptModel { values: SystemTray.items.values }

                delegate: MouseArea {
                    id: tray
                    required property var modelData
                    readonly property string iconSource: modelData?.icon ?? ""
                    width: 32
                    height: 36
                    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                    onClicked: mouse => {
                        if (mouse.button === Qt.MiddleButton) modelData.secondaryActivate()
                        else if (mouse.button === Qt.LeftButton && !modelData.onlyMenu) modelData.activate()
                        else if (modelData.hasMenu) {
                            const p = mapToItem(null, 0, height + 8)
                            modelData.display(bar, p.x, p.y)
                        }
                    }
                    IconImage {
                        anchors.centerIn: parent
                        implicitSize: 18
                        source: tray.iconSource
                        // symbolicアイコンは文字色に塗り替える
                        layer.enabled: tray.iconSource.includes("-symbolic")
                        layer.effect: MultiEffect { brightness: 1; colorization: 1; colorizationColor: Theme.colors.fg }
                    }
                }
            }
        }

        Rectangle {
            implicitWidth: status.implicitWidth + 8
            implicitHeight: 36
            radius: 18
            color: Theme.colors.secondaryContainer

            Row {
                id: status
                anchors.centerIn: parent

                IconButton {
                    icon: !bar.device ? "signal_disconnected" : bar.device.type === DeviceType.Wifi ? "wifi" : "lan"
                    foreground: Theme.colors.secondaryContainerFg
                    onClicked: Globals.toggle("control", bar.screen)
                }
                IconButton {
                    icon: bar.sink?.audio.muted ? "volume_off" : (bar.sink?.audio.volume ?? 0) < 0.5 ? "volume_down" : "volume_up"
                    filled: true
                    foreground: Theme.colors.secondaryContainerFg
                    onClicked: mouse => {
                        if (mouse.button === Qt.LeftButton) Globals.toggle("control", bar.screen)
                        else if (mouse.button === Qt.RightButton) Globals.toggle("audio", bar.screen)
                        else if (bar.sink) bar.sink.audio.muted = !bar.sink.audio.muted
                    }
                    onScrolled: step => {
                        if (bar.sink) bar.sink.audio.volume = Math.min(1, Math.max(0, bar.sink.audio.volume + step * 0.05))
                    }
                }
            }
        }

        Rectangle {
            implicitWidth: time.implicitWidth + 28
            implicitHeight: 36
            radius: clockArea.pressed ? 10 : Globals.panel === "calendar" ? 12 : 18
            color: Theme.colors.primaryContainer
            Behavior on radius { Spatial { fast: true } }

            Label {
                id: time
                anchors.centerIn: parent
                font.features: ({ "tnum": 1 })
                text: clock.date.toLocaleString(Qt.locale("ja_JP"), "M/d(ddd)  HH:mm")
                color: Theme.colors.primaryContainerFg
                font.weight: Font.Medium
            }
            MouseArea {
                id: clockArea
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: Globals.toggle("calendar", bar.screen)
            }
        }

        IconButton {
            icon: "power_settings_new"
            square: Globals.panel === "session"
            background: Theme.colors.errorContainer
            foreground: Theme.colors.errorContainerFg
            onClicked: Globals.toggle("session", bar.screen)
        }
    }
}
