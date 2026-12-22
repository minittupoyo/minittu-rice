import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.common

PanelWindow {
    id: window

    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: Theme.colors.surfaceContainer
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "rice-wallpaper"

    readonly property string target: Globals.wallpaper ? "file://" + Globals.wallpaper : ""
    property bool settling: false

    function commit() {
        base.source = next.source
        settling = true
        finish()
    }

    // baseの読み込みが終わるまで上の画像を残す
    function finish() {
        if (!settling || base.status !== Image.Ready) return
        settling = false
        next.progress = 0
        next.source = ""
    }

    function change() {
        if (!base.source.toString() || Globals.transition === "none") {
            base.source = target
            return
        }
        if (next.source.toString()) {
            animation.stop()
            base.source = next.source
            next.progress = 0
        }
        settling = false
        next.type = Globals.plan.type
        next.origin = Globals.plan.origin
            ? Qt.point(Globals.plan.origin.x - screen.x, Globals.plan.origin.y - screen.y)
            : Qt.point(width * Globals.plan.x, height * Globals.plan.y)
        next.source = target
        start()
    }

    function start() {
        if (next.status === Image.Ready && !animation.running && !settling) animation.start()
    }

    onTargetChanged: change()
    Component.onCompleted: base.source = target

    Image {
        id: base
        anchors.fill: parent
        sourceSize: Qt.size(width, height)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        retainWhileLoading: true
        onStatusChanged: window.finish()
    }

    TransitionImage {
        id: next
        anchors.fill: parent
        onStatusChanged: window.start()
    }

    // awwwの既定値と同じ長さとカーブ
    NumberAnimation {
        id: animation
        target: next
        property: "progress"
        from: 0
        to: 1
        duration: 3000
        easing.type: Easing.BezierSpline
        easing.bezierCurve: [0.54, 0, 0.34, 0.99, 1, 1]
        onFinished: window.commit()
    }
}
