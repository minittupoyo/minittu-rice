import QtQuick
import QtQuick.Effects
import QtQuick.Shapes

// awwwの切り替えを参考に、新しい画像の切り抜き形状を動かす
Item {
    id: root
    property url source
    property string type: "fade"
    property point origin: Qt.point(width / 2, height / 2)
    property real progress: 0
    readonly property alias status: image.status

    readonly property bool circle: ["grow", "center", "any", "outer"].includes(type)
    readonly property real maxRadius: Math.hypot(Math.max(origin.x, width - origin.x), Math.max(origin.y, height - origin.y))

    // 0度は右から左、90度は上から下
    readonly property real angle: ({ right: 0, top: 90, left: 180, bottom: 270 })[type] ?? 45

    function sweep() {
        const a = angle * Math.PI / 180
        const dx = -Math.cos(a), dy = Math.sin(a)
        const along = (Math.abs(dx) * width + Math.abs(dy) * height) / 2
        const across = (Math.abs(dy) * width + Math.abs(dx) * height) / 2
        const amplitude = type === "wave" ? 24 : 0
        const front = -along - amplitude + progress * 2 * (along + amplitude)
        const at = (d, t) => Qt.point(width / 2 + dx * d - dy * t, height / 2 + dy * d + dx * t)

        const points = []
        for (let t = -across; t < across + 8; t += 8)
            points.push(at(front + amplitude * Math.sin(t / 140 * 2 * Math.PI), t))
        const back = -along - 2 * amplitude - 1
        points.push(at(back, across + 8), at(back, -across), points[0])
        return points
    }

    Image {
        id: image
        anchors.fill: parent
        source: root.source
        sourceSize: Qt.size(width, height)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        visible: false
    }

    Item {
        id: mask
        anchors.fill: parent

        Rectangle {
            visible: root.circle
            // outerは古い画像を円の内側に残して縮める
            readonly property real r: root.maxRadius * (root.type === "outer" ? 1 - root.progress : root.progress)
            x: root.origin.x - r
            y: root.origin.y - r
            width: 2 * r
            height: 2 * r
            radius: r
        }

        Shape {
            anchors.fill: parent
            visible: !root.circle && root.type !== "fade"
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: "transparent"
                fillColor: "white"
                PathPolyline { path: root.type === "fade" || root.circle ? [] : root.sweep() }
            }
        }
    }

    // 非表示のlayerは形の変化が反映されないため明示的に更新する
    ShaderEffectSource {
        id: maskTexture
        anchors.fill: parent
        sourceItem: mask
        hideSource: true
        visible: false
    }

    MultiEffect {
        anchors.fill: parent
        source: image
        opacity: root.progress <= 0 ? 0 : root.type === "fade" ? root.progress : 1
        maskEnabled: root.type !== "fade"
        maskSource: maskTexture
        maskInverted: root.type === "outer"
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1
    }
}
