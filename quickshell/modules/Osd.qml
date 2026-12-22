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
    property bool showing: false
    property bool alive: false

    function show(target, glyph) {
        if (!ready || Globals.panel === "control") return
        node = target
        icon = glyph
        screen = Globals.focusedScreen()
        alive = true
        showing = true
        hide.restart()
    }

    function showSink() { show(sink, sink.audio.muted ? "volume_off" : "volume_up") }

    PwObjectTracker { objects: [root.sink, root.source] }

    // 起動直後の初期値反映では表示しない
    Timer { running: true; interval: 1000; onTriggered: root.ready = true }
    Timer { id: hide; interval: 1500; onTriggered: root.showing = false }
    Timer { running: root.alive && !root.showing; interval: 300; onTriggered: root.alive = false }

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
        active: root.alive

        PanelWindow {
            screen: root.screen
            anchors.bottom: true
            margins.bottom: 56
            implicitWidth: 340
            implicitHeight: 96
            color: "transparent"
            mask: Region {}
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "rice-osd"

            Rectangle {
                id: pill
                property bool entered: false
                readonly property bool shown: entered && root.showing
                Component.onCompleted: entered = true

                width: parent.width
                height: 72
                y: shown ? 0 : 24
                opacity: shown ? 1 : 0
                scale: shown ? 1 : 0.85
                Behavior on y { Spatial { fast: true } }
                Behavior on scale { Spatial { fast: true } }
                Behavior on opacity { NumberAnimation { duration: 180 } }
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
                    font.features: ({ "tnum": 1 })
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
