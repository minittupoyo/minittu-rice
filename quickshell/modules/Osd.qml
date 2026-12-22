import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import qs.common

Scope {
    id: root
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    property var node: null
    property string icon: ""
    property var screen: null
    property bool ready: false

    function show(target, glyph) {
        if (!ready || Globals.panel === "control") return
        node = target
        icon = glyph
        screen = Globals.focusedScreen()
        hide.restart()
    }

    function showSink() { show(sink, sink.audio.muted ? "volume_off" : "volume_up") }

    PwObjectTracker { objects: [root.sink, root.source] }

    // 起動直後の初期値反映では表示しない
    Timer { running: true; interval: 1000; onTriggered: root.ready = true }
    Timer { id: hide; interval: 1500; onTriggered: root.node = null }

    Connections {
        target: root.sink?.audio ?? null
        function onVolumeChanged() { root.showSink() }
        function onMutedChanged() { root.showSink() }
    }
    Connections {
        target: root.source?.audio ?? null
        function onMutedChanged() { root.show(root.source, root.source.audio.muted ? "mic_off" : "mic") }
    }

    LazyLoader {
        active: root.node !== null

        PanelWindow {
            screen: root.screen
            anchors.bottom: true
            margins.bottom: 80
            implicitWidth: 340
            implicitHeight: 72
            color: "transparent"
            mask: Region {}
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "rice-osd"

            Rectangle {
                anchors.fill: parent
                radius: height / 2
                color: Theme.colors.surfaceContainer

                Slider {
                    anchors { left: parent.left; leftMargin: 16; right: percent.left; rightMargin: 10; verticalCenter: parent.verticalCenter }
                    icon: root.icon
                    value: root.node?.audio.muted ? 0 : root.node?.audio.volume ?? 0
                }
                Label {
                    id: percent
                    anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
                    width: 44
                    horizontalAlignment: Text.AlignRight
                    font.pixelSize: 16
                    font.weight: Font.DemiBold
                    font.variableAxes: Theme.rounded
                    text: Math.round((root.node?.audio.volume ?? 0) * 100) + "%"
                }
                // ミュート時はトラックが空になるためアイコンを重ねる
                Icon {
                    anchors { left: parent.left; leftMargin: 34; verticalCenter: parent.verticalCenter }
                    visible: root.node?.audio.muted ?? false
                    text: root.icon
                    size: 20
                    color: Theme.colors.secondaryContainerFg
                }
            }
        }
    }
}
