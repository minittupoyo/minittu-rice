import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Services.Pipewire
import qs.common

Panel {
    name: "control"
    panelWidth: 420
    placement: "right"

    content: Component {
        Column {
            id: view
            spacing: 12

            readonly property var sink: Pipewire.defaultAudioSink
            readonly property var source: Pipewire.defaultAudioSource
            readonly property var sinks: Pipewire.nodes.values.filter(n => n.audio && n.isSink && !n.isStream)
            readonly property var adapter: Bluetooth.defaultAdapter

            PwObjectTracker { objects: [view.sink, view.source, ...view.sinks] }

            readonly property var player: Globals.player

            component Toggle: Rectangle {
                id: toggle
                property string icon
                property string label
                property bool on: false
                readonly property color fg: on ? Theme.colors.primaryFg : Theme.colors.fg
                signal clicked()

                Layout.fillWidth: true
                Layout.preferredWidth: 180
                implicitHeight: 64
                radius: press.pressed ? 12 : on ? 20 : 32
                color: on ? Theme.colors.primary : Theme.colors.surfaceContainerHighest
                Behavior on radius { Spatial { fast: true } }
                Behavior on color { Effects {} }

                Row {
                    anchors { left: parent.left; leftMargin: 20; verticalCenter: parent.verticalCenter }
                    spacing: 12
                    Icon { text: toggle.icon; color: toggle.fg; filled: toggle.on; size: 24; anchors.verticalCenter: parent.verticalCenter }
                    Label { text: toggle.label; color: toggle.fg; font.weight: Font.Medium; anchors.verticalCenter: parent.verticalCenter }
                }
                MouseArea { id: press; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: toggle.clicked() }
            }

            component VolumeSlider: Slider {
                property var node
                property string onIcon
                property string mutedIcon
                width: view.width - 56
                value: node?.audio.volume ?? 0
                icon: node?.audio.muted ? mutedIcon : onIcon
                onMoved: v => node.audio.volume = v
            }

            component VolumeRow: Row {
                id: volume
                property var node
                property string icon
                property string mutedIcon
                spacing: 8
                visible: !!node
                VolumeSlider { node: volume.node; onIcon: volume.icon; mutedIcon: volume.mutedIcon }
                IconButton {
                    readonly property bool muted: volume.node?.audio.muted ?? false
                    anchors.verticalCenter: parent.verticalCenter
                    implicitWidth: 48
                    implicitHeight: 40
                    square: muted
                    icon: muted ? volume.mutedIcon : volume.icon
                    background: muted ? Theme.colors.errorContainer : Theme.colors.surfaceContainerHighest
                    foreground: muted ? Theme.colors.errorContainerFg : Theme.colors.fg
                    onClicked: volume.node.audio.muted = !muted
                }
            }

            GridLayout {
                width: parent.width
                columns: 2
                rowSpacing: 6
                columnSpacing: 6
                Toggle {
                    icon: "dark_mode"
                    label: "ダーク"
                    on: Globals.mode === "dark"
                    onClicked: Globals.applyTheme(Globals.wallpaper, on ? "light" : "dark")
                }
                Toggle {
                    icon: "do_not_disturb_on"
                    label: "通知オフ"
                    on: Globals.dnd
                    onClicked: Globals.dnd = !Globals.dnd
                }
                Toggle {
                    visible: !!view.adapter
                    icon: "bluetooth"
                    label: "Bluetooth"
                    on: view.adapter?.enabled ?? false
                    onClicked: view.adapter.enabled = !view.adapter.enabled
                }
                Toggle {
                    icon: "wallpaper"
                    label: "壁紙"
                    onClicked: Globals.toggle("wallpaper", Globals.panelScreen)
                }
            }

            Rectangle {
                width: parent.width
                height: 120
                radius: 28
                visible: !!view.player?.trackTitle
                color: Theme.colors.tertiaryContainer

                Timer {
                    running: view.player?.isPlaying ?? false
                    interval: 1000
                    repeat: true
                    onTriggered: view.player.positionChanged()
                }

                AlbumArt {
                    id: art
                    anchors { left: parent.left; top: parent.top; margins: 16 }
                    width: 56
                    height: 56
                    radius: 18
                    source: view.player?.trackArtUrl ?? ""
                }
                Column {
                    anchors { left: art.available ? art.right : parent.left; leftMargin: art.available ? 12 : 16; right: playButton.left; rightMargin: 12; verticalCenter: playButton.verticalCenter }
                    Label { width: parent.width; text: view.player?.trackTitle ?? ""; font.pixelSize: 17; font.weight: Font.DemiBold; font.variableAxes: Theme.rounded; color: Theme.colors.tertiaryContainerFg }
                    Label { width: parent.width; text: view.player?.trackArtist ?? ""; color: Theme.colors.tertiaryContainerFg }
                }
                IconButton {
                    id: playButton
                    anchors { right: parent.right; rightMargin: 16; top: parent.top; topMargin: 16 }
                    implicitWidth: 56
                    implicitHeight: 56
                    size: 30
                    filled: true
                    square: view.player?.isPlaying ?? false
                    icon: view.player?.isPlaying ? "pause" : "play_arrow"
                    background: Theme.colors.tertiary
                    foreground: Theme.colors.tertiaryFg
                    onClicked: view.player.togglePlaying()
                }
                RowLayout {
                    anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 11; bottomMargin: 9 }
                    IconButton { icon: "skip_previous"; filled: true; implicitWidth: 28; implicitHeight: 28; foreground: Theme.colors.tertiaryContainerFg; onClicked: view.player.previous() }
                    WavyProgress {
                        Layout.fillWidth: true
                        wavy: view.player?.isPlaying ?? false
                        value: view.player?.length > 0 ? view.player.position / view.player.length : 0
                        seekable: !!view.player && view.player.canSeek && view.player.positionSupported && view.player.lengthSupported
                        color: Theme.colors.tertiary
                        trackColor: Qt.alpha(Theme.colors.tertiary, 0.3)
                        onSeek: v => view.player.position = v * view.player.length
                    }
                    IconButton { icon: "skip_next"; filled: true; implicitWidth: 28; implicitHeight: 28; foreground: Theme.colors.tertiaryContainerFg; onClicked: view.player.next() }
                }
            }

            VolumeRow { node: view.sink; icon: "volume_up"; mutedIcon: "volume_off" }
            VolumeRow { node: view.source; icon: "mic"; mutedIcon: "mic_off" }

            Column {
                width: parent.width
                spacing: 2
                visible: view.sinks.length > 1

                Repeater {
                    model: view.sinks

                    Rectangle {
                        id: output
                        required property var modelData
                        required property int index
                        readonly property bool current: modelData === view.sink
                        readonly property color fg: current ? Theme.colors.secondaryContainerFg : Theme.colors.fg
                        readonly property real top_: current ? 22 : index === 0 ? 20 : 6
                        readonly property real bottom_: current ? 22 : index === view.sinks.length - 1 ? 20 : 6

                        width: view.width
                        height: 44
                        topLeftRadius: top_
                        topRightRadius: top_
                        bottomLeftRadius: bottom_
                        bottomRightRadius: bottom_
                        color: current ? Theme.colors.secondaryContainer : Theme.colors.surfaceContainerLow

                        Icon { id: mark; anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter } text: output.current ? "check" : "speaker"; size: 18; color: output.fg }
                        Label { anchors { left: mark.right; leftMargin: 10; right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter } text: output.modelData.description || output.modelData.name; color: output.fg; font.weight: output.current ? Font.Medium : Font.Normal }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Pipewire.preferredDefaultAudioSink = output.modelData }
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 40
                radius: audioArea.pressed ? 10 : 20
                color: Theme.colors.surfaceContainerHighest
                Behavior on radius { Spatial { fast: true } }

                Row {
                    anchors.centerIn: parent
                    spacing: 8
                    Icon { text: "tune"; size: 18; anchors.verticalCenter: parent.verticalCenter }
                    Label { text: "オーディオ設定"; font.weight: Font.Medium; anchors.verticalCenter: parent.verticalCenter }
                }
                MouseArea { id: audioArea; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Globals.toggle("audio", Globals.panelScreen) }
            }

            Item {
                width: parent.width
                height: 28
                Label { x: 8; anchors.verticalCenter: parent.verticalCenter; text: "通知"; font.variableAxes: Theme.rounded; font.pixelSize: 18; font.weight: Font.DemiBold }
                IconButton {
                    anchors.right: parent.right
                    icon: "delete_sweep"
                    onClicked: [...Notifications.list].forEach(n => n.dismiss())
                }
            }

            // 一覧の高さは固定し、外側だけを伸縮させて削除の動きを残す
            Item {
                id: frame
                width: parent.width
                readonly property real target: Math.min(history.contentHeight, 360)
                property real extent
                // 縮むときは残りが詰まり始めるまで待つ
                onTargetChanged: {
                    if (target < extent) {
                        hold.restart()
                    } else {
                        hold.stop()
                        extent = target
                    }
                }
                Component.onCompleted: extent = target
                height: extent
                visible: height > 0
                clip: true
                Behavior on height { Spatial { fast: true } }
                Timer { id: hold; interval: 140; onTriggered: frame.extent = frame.target }

                CardList {
                    id: history
                    width: parent.width
                    height: 360
                    model: ScriptModel { values: [...Notifications.list].reverse() }
                    delegate: NotificationCard {
                        required property var modelData
                        width: history.width
                        notification: modelData
                    }
                }
            }

            Label {
                visible: Notifications.list.length === 0 && frame.height < 1
                text: "通知はありません"
                leftPadding: 8
                bottomPadding: 8
                color: Theme.colors.fgVariant
            }
        }
    }
}
