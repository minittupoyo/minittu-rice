import QtQuick
import QtQuick.Shapes

// cookie形状。amplitudeが0なら円
Shape {
    id: root
    property color color: Theme.colors.primaryContainer
    property int sides: 9
    property real amplitude: 0.07

    preferredRendererType: Shape.CurveRenderer
    Behavior on amplitude { Spatial {} }

    ShapePath {
        fillColor: root.color
        strokeColor: "transparent"
        PathPolyline {
            path: Array.from({ length: 181 }, (_, i) => {
                const t = i / 180 * 2 * Math.PI
                const r = 1 - root.amplitude * (1 - Math.cos(root.sides * t))
                return Qt.point(root.width / 2 * (1 + r * Math.sin(t)), root.height / 2 * (1 - r * Math.cos(t)))
            })
        }
    }
}
