import QtQuick
import QtQuick.Shapes

Item {
    id: root
    property real value: 0
    property bool wavy: true
    property real phase: 0
    property real amplitude: wavy ? 3 : 0
    readonly property real split: Math.max(0, Math.min(1, value)) * width

    implicitHeight: 14
    Behavior on amplitude { NumberAnimation { duration: 300 } }
    NumberAnimation on phase { running: root.wavy && root.visible; from: 0; to: 2 * Math.PI; duration: 1200; loops: Animation.Infinite }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: Theme.colors.primary
            strokeWidth: 4
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathPolyline {
                path: Array.from({ length: Math.floor(root.split / 2) + 1 }, (_, i) =>
                    Qt.point(i * 2, root.height / 2 + root.amplitude * Math.sin(i * 2 / 36 * 2 * Math.PI - root.phase)))
            }
        }
        ShapePath {
            strokeColor: Theme.colors.secondaryContainer
            strokeWidth: 4
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            startX: Math.min(root.width, root.split + 8)
            startY: root.height / 2
            PathLine { x: root.width; y: root.height / 2 }
        }
    }
}
