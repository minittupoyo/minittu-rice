import QtQuick
import QtQuick.Shapes

Item {
    id: root
    property real value: 0
    property bool wavy: true
    property bool seekable: false
    property color color: Theme.colors.primary
    property color trackColor: Theme.colors.secondaryContainer
    property real phase: 0
    property real amplitude: wavy ? 3 : 0
    // ドラッグ中は操作位置を表示し、離したときに確定する
    property real dragValue: 0
    readonly property real shown: area.pressed ? dragValue : value
    // つまみが端で切れないように内側に収める
    readonly property real split: 2 + Math.max(0, Math.min(1, shown)) * (width - 4)
    signal seek(real value)

    implicitHeight: 24
    Behavior on amplitude { NumberAnimation { duration: 300 } }
    NumberAnimation on phase { running: root.wavy && root.visible; from: 0; to: 2 * Math.PI; duration: 1200; loops: Animation.Infinite }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: root.color
            strokeWidth: 4
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathPolyline {
                path: Array.from({ length: Math.floor(Math.max(0, root.split - (root.seekable ? 8 : 0)) / 2) + 1 }, (_, i) =>
                    Qt.point(i * 2, root.height / 2 + root.amplitude * Math.sin(i * 2 / 36 * 2 * Math.PI - root.phase)))
            }
        }
        ShapePath {
            strokeColor: root.trackColor
            strokeWidth: 4
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            startX: Math.min(root.width - 2, root.split + 8)
            startY: root.height / 2
            PathLine { x: root.width - 2; y: root.height / 2 }
        }
    }

    // トラックの終端
    Rectangle {
        x: root.width - width
        anchors.verticalCenter: parent.verticalCenter
        visible: root.split < root.width - 12
        width: 4
        height: 4
        radius: 2
        color: root.color
    }

    Rectangle {
        x: root.split - width / 2
        anchors.verticalCenter: parent.verticalCenter
        visible: root.seekable
        width: area.pressed ? 2 : 4
        height: area.pressed ? 22 : area.containsMouse ? 20 : 16
        radius: width / 2
        color: root.color
        Behavior on height { Spatial { fast: true } }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        enabled: root.seekable
        hoverEnabled: true
        preventStealing: true
        cursorShape: root.seekable ? Qt.PointingHandCursor : Qt.ArrowCursor
        function at(x) { return Math.max(0, Math.min(1, (x - 2) / (width - 4))) }
        onPressed: mouse => root.dragValue = at(mouse.x)
        onPositionChanged: mouse => { if (pressed) root.dragValue = at(mouse.x) }
        onReleased: root.seek(root.dragValue)
    }
}
