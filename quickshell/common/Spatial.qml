import QtQuick

NumberAnimation {
    property bool fast: false
    duration: fast ? 350 : 500
    easing.type: Easing.BezierSpline
    easing.bezierCurve: fast ? Theme.spatialFast : Theme.spatial
}
