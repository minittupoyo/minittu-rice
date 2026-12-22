import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.common

PanelWindow {
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: Theme.colors.surfaceContainer
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "rice-wallpaper"

    Image {
        anchors.fill: parent
        source: Globals.wallpaper ? "file://" + Globals.wallpaper : ""
        sourceSize: Qt.size(width, height)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        retainWhileLoading: true
    }
}
