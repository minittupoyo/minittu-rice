import QtQuick
import Quickshell
import Quickshell.Wayland

LazyLoader {
    id: loader
    required property string name
    property Component content
    property int panelWidth: 400
    property string placement: "center"

    active: Globals.panel === name

    PanelWindow {
        screen: Globals.panelScreen
        color: "transparent"
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "rice-panel"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        MouseArea {
            anchors.fill: parent
            onClicked: Globals.panel = ""
        }

        Rectangle {
            width: loader.panelWidth
            height: body.implicitHeight + 32
            x: loader.placement === "right" ? parent.width - width - 300
             : Math.round((parent.width - width) / 2)
            y: loader.placement === "center" ? Math.round((parent.height - height) / 2) : Theme.barHeight + Theme.barMargin * 2
            radius: 36
            color: Theme.colors.surfaceContainer
            transformOrigin: loader.placement === "right" ? Item.TopRight : Item.Center

            opacity: 0
            scale: 0.85
            Component.onCompleted: { opacity = 1; scale = 1 }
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
