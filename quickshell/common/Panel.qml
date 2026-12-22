import QtQuick
import Quickshell
import Quickshell.Wayland

LazyLoader {
    id: loader
    required property string name
    property Component content
    property int panelWidth: 400
    property string placement: "center"

    readonly property bool open: Globals.panel === name
    property bool alive: false
    property var target: null
    onOpenChanged: if (open) { target = Globals.panelScreen; alive = true }
    Component.onCompleted: if (open) { target = Globals.panelScreen; alive = true }
    active: open || alive

    PanelWindow {
        id: window
        property bool entered: false
        readonly property bool shown: entered && loader.open
        Component.onCompleted: entered = true

        screen: loader.target
        // 閉じている間は入力を下に通す
        mask: loader.open ? null : none
        Region { id: none }
        Timer { running: !loader.open; interval: 250; onTriggered: loader.alive = false }
        color: "transparent"
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "rice-panel"
        WlrLayershell.keyboardFocus: loader.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        MouseArea {
            anchors.fill: parent
            onClicked: Globals.panel = ""
        }

        Rectangle {
            width: loader.panelWidth
            height: body.implicitHeight + 32
            x: loader.placement === "right" ? parent.width - width - Theme.barMargin
             : Math.round((parent.width - width) / 2)
            y: loader.placement === "center" ? Math.round((parent.height - height) / 2) : Theme.barHeight + Theme.barMargin * 2
            radius: 36
            color: Theme.colors.surfaceContainer
            transformOrigin: loader.placement === "right" ? Item.TopRight : Item.Center

            opacity: window.shown ? 1 : 0
            scale: window.shown ? 1 : 0.85
            Behavior on opacity { NumberAnimation { duration: 150 } }
            Behavior on scale { Spatial { fast: true } }

            MouseArea { anchors.fill: parent }

            FocusScope {
                anchors.fill: parent
                anchors.margins: 16
                focus: true
                Keys.onEscapePressed: Globals.panel = ""

                Loader {
                    id: body
                    width: parent.width
                    focus: true
                    sourceComponent: loader.content
                }
            }
        }
    }
}
