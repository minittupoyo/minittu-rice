pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    readonly property alias colors: blended

    readonly property string fontFamily: "Google Sans Flex"
    // 見出し用の丸ゴシック化
    readonly property var rounded: ({ "ROND": 100 })
    readonly property string iconFont: "Material Symbols Rounded"
    readonly property int fontSize: 14
    readonly property int barHeight: 48

    // M3 Expressiveのモーション。spatialはオーバーシュートあり
    readonly property var spatialFast: [0.42, 1.67, 0.21, 0.9, 1, 1]
    readonly property var spatial: [0.38, 1.21, 0.22, 1, 1, 1]
    readonly property var effects: [0.34, 0.8, 0.34, 1, 1, 1]
    readonly property int barMargin: 8

    // 配色の切り替えをなめらかにする
    QtObject {
        id: blended
        property color surface: adapter.surface
        property color surfaceContainerLow: adapter.surfaceContainerLow
        property color surfaceContainer: adapter.surfaceContainer
        property color surfaceContainerHigh: adapter.surfaceContainerHigh
        property color surfaceContainerHighest: adapter.surfaceContainerHighest
        property color fg: adapter.fg
        property color fgVariant: adapter.fgVariant
        property color primary: adapter.primary
        property color primaryFg: adapter.primaryFg
        property color primaryContainer: adapter.primaryContainer
        property color primaryContainerFg: adapter.primaryContainerFg
        property color secondary: adapter.secondary
        property color secondaryFg: adapter.secondaryFg
        property color secondaryContainer: adapter.secondaryContainer
        property color secondaryContainerFg: adapter.secondaryContainerFg
        property color tertiary: adapter.tertiary
        property color tertiaryFg: adapter.tertiaryFg
        property color tertiaryContainer: adapter.tertiaryContainer
        property color tertiaryContainerFg: adapter.tertiaryContainerFg
        property color outline: adapter.outline
        property color outlineVariant: adapter.outlineVariant
        property color error: adapter.error
        property color errorFg: adapter.errorFg
        property color errorContainer: adapter.errorContainer
        property color errorContainerFg: adapter.errorContainerFg

        Behavior on surface { ColorAnimation { duration: 400 } }
        Behavior on surfaceContainerLow { ColorAnimation { duration: 400 } }
        Behavior on surfaceContainer { ColorAnimation { duration: 400 } }
        Behavior on surfaceContainerHigh { ColorAnimation { duration: 400 } }
        Behavior on surfaceContainerHighest { ColorAnimation { duration: 400 } }
        Behavior on fg { ColorAnimation { duration: 400 } }
        Behavior on fgVariant { ColorAnimation { duration: 400 } }
        Behavior on primary { ColorAnimation { duration: 400 } }
        Behavior on primaryFg { ColorAnimation { duration: 400 } }
        Behavior on primaryContainer { ColorAnimation { duration: 400 } }
        Behavior on primaryContainerFg { ColorAnimation { duration: 400 } }
        Behavior on secondary { ColorAnimation { duration: 400 } }
        Behavior on secondaryFg { ColorAnimation { duration: 400 } }
        Behavior on secondaryContainer { ColorAnimation { duration: 400 } }
        Behavior on secondaryContainerFg { ColorAnimation { duration: 400 } }
        Behavior on tertiary { ColorAnimation { duration: 400 } }
        Behavior on tertiaryFg { ColorAnimation { duration: 400 } }
        Behavior on tertiaryContainer { ColorAnimation { duration: 400 } }
        Behavior on tertiaryContainerFg { ColorAnimation { duration: 400 } }
        Behavior on outline { ColorAnimation { duration: 400 } }
        Behavior on outlineVariant { ColorAnimation { duration: 400 } }
        Behavior on error { ColorAnimation { duration: 400 } }
        Behavior on errorFg { ColorAnimation { duration: 400 } }
        Behavior on errorContainer { ColorAnimation { duration: 400 } }
        Behavior on errorContainerFg { ColorAnimation { duration: 400 } }
    }

    FileView {
        path: Globals.stateDir + "/colors.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()

        JsonAdapter {
            id: adapter
            property color surface: "#fbf8ff"
            property color surfaceContainerLow: "#f5f2fa"
            property color surfaceContainer: "#efedf4"
            property color surfaceContainerHigh: "#eae7ef"
            property color surfaceContainerHighest: "#e4e1e9"
            property color fg: "#1b1b21"
            property color fgVariant: "#46464f"
            property color primary: "#545a92"
            property color primaryFg: "#ffffff"
            property color primaryContainer: "#e0e0ff"
            property color primaryContainerFg: "#3c4279"
            property color secondary: "#5c5d72"
            property color secondaryFg: "#ffffff"
            property color secondaryContainer: "#e1e0f9"
            property color secondaryContainerFg: "#444559"
            property color tertiary: "#78536b"
            property color tertiaryFg: "#ffffff"
            property color tertiaryContainer: "#ffd8ee"
            property color tertiaryContainerFg: "#5e3c53"
            property color outline: "#777680"
            property color outlineVariant: "#c7c5d0"
            property color error: "#ba1a1a"
            property color errorFg: "#ffffff"
            property color errorContainer: "#ffdad6"
            property color errorContainerFg: "#93000a"
        }
    }
}
