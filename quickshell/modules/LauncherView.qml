import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.common

Column {
    id: view
    property bool clipboard: false
    property var history: []
    property point pointer: Qt.point(-1, -1)
    spacing: 12

    readonly property var results: {
        const q = input.text.trim().toLowerCase()
        if (clipboard)
            return history.filter(e => e.name.toLowerCase().includes(q))
        if (q.startsWith(">"))
            return [{ name: q.slice(1).trim(), comment: "コマンドを実行", glyph: "terminal", command: input.text.trim().slice(1) }]

        const score = app => {
            const name = app.name.toLowerCase()
            if (name.startsWith(q)) return 3
            if (name.includes(q)) return 2
            const rest = [app.genericName, app.id, ...app.keywords].join(" ").toLowerCase()
            return rest.includes(q) ? 1 : 0
        }
        return DesktopEntries.applications.values
            .filter(a => !q || score(a))
            .sort((a, b) => (q ? score(b) - score(a) : 0)
                || (Globals.usage[b.id] ?? 0) - (Globals.usage[a.id] ?? 0)
                || a.name.localeCompare(b.name))
    }

    // 一覧の更新後に先頭を選び直す
    onResultsChanged: Qt.callLater(() => {
        list.currentIndex = 0
        list.positionViewAtBeginning()
    })

    function run(item) {
        if (!item) return
        Globals.panel = ""
        if (clipboard) {
            Quickshell.execDetached(["sh", "-c", 'cliphist decode "$1" | wl-copy', "sh", item.key])
        } else if (item.glyph) {
            Quickshell.execDetached(["sh", "-c", item.command])
        } else {
            Globals.launch(item)
        }
    }

    Process {
        running: view.clipboard
        command: ["cliphist", "list"]
        stdout: StdioCollector {
            onStreamFinished: view.history = text.split("\n").filter(Boolean).map(line => {
                const tab = line.indexOf("\t")
                return { key: line.slice(0, tab), name: line.slice(tab + 1), glyph: "content_paste" }
            })
        }
    }

    Rectangle {
        width: parent.width
        height: 56
        radius: 28
        color: Theme.colors.surfaceContainerHighest

        MaterialShape {
            id: badge
            anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter }
            width: 40
            height: 40
            color: Theme.colors.primary
            // 入力のたびに回転する
            rotation: input.text.length * 40
            Behavior on rotation { Spatial {} }
        }
        Icon {
            anchors.centerIn: badge
            text: view.clipboard ? "content_paste_search" : "search"
            color: Theme.colors.primaryFg
            size: 20
        }
        TextInput {
            id: input
            anchors { left: badge.right; leftMargin: 10; right: parent.right; rightMargin: 20; verticalCenter: parent.verticalCenter }
            focus: true
            clip: true
            color: Theme.colors.fg
            font.family: Theme.fontFamily
            font.pixelSize: 17
            onAccepted: view.run(view.results[list.currentIndex])
            Keys.onDownPressed: list.incrementCurrentIndex()
            Keys.onUpPressed: list.decrementCurrentIndex()
            Keys.onTabPressed: list.incrementCurrentIndex()
            Keys.onBacktabPressed: list.decrementCurrentIndex()

            Label {
                visible: !input.text && !input.preeditText
                anchors.fill: parent
                text: view.clipboard ? "クリップボード履歴を検索" : "アプリを検索(> でコマンド実行)"
                color: Theme.colors.fgVariant
                font.pixelSize: 17
            }
        }
    }

    ListView {
        id: list
        width: parent.width
        height: 7 * 58 - 2
        clip: true
        spacing: 2
        model: ScriptModel { values: view.results }

        add: Transition { NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 180 } }
        remove: Transition { NumberAnimation { property: "opacity"; to: 0; duration: 90 } }
        displaced: Transition {
            Spatial { property: "y"; fast: true }
            NumberAnimation { property: "opacity"; to: 1; duration: 150 }
        }
        move: Transition {
            Spatial { property: "y"; fast: true }
            NumberAnimation { property: "opacity"; to: 1; duration: 150 }
        }
        boundsBehavior: Flickable.StopAtBounds

        // segmented list
        delegate: Rectangle {
            id: row
            required property var modelData
            required property int index
            readonly property bool selected: ListView.isCurrentItem
            readonly property real top_: selected ? 28 : index === 0 ? 24 : 6
            readonly property real bottom_: selected ? 28 : index === list.count - 1 ? 24 : 6
            readonly property color fg: selected ? Theme.colors.primaryContainerFg : Theme.colors.fg

            width: list.width
            height: 56
            topLeftRadius: top_
            topRightRadius: top_
            bottomLeftRadius: bottom_
            bottomRightRadius: bottom_
            color: selected ? Theme.colors.primaryContainer : Theme.colors.surfaceContainerLow
            Behavior on topLeftRadius { Spatial { fast: true } }
            Behavior on topRightRadius { Spatial { fast: true } }
            Behavior on bottomLeftRadius { Spatial { fast: true } }
            Behavior on bottomRightRadius { Spatial { fast: true } }
            Behavior on color { Effects {} }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                // スクロールで項目が動いただけの場合は選択しない
                onPositionChanged: mouse => {
                    const p = mapToItem(null, mouse.x, mouse.y)
                    if (view.pointer.x >= 0 && Math.hypot(p.x - view.pointer.x, p.y - view.pointer.y) > 0.5)
                        list.currentIndex = row.index
                    view.pointer = p
                }
                onClicked: view.run(row.modelData)
            }

            Item {
                id: iconSlot
                anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter }
                width: 32
                height: 32
                IconImage {
                    anchors.fill: parent
                    visible: !row.modelData.glyph
                    source: row.modelData.glyph ? "" : Icons.path(row.modelData.icon, "application-x-executable")
                }
                Icon {
                    anchors.centerIn: parent
                    visible: !!row.modelData.glyph
                    text: row.modelData.glyph ?? ""
                    color: row.fg
                    size: 24
                }
            }
            Column {
                anchors { left: iconSlot.right; leftMargin: 14; right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
                Label { width: parent.width; text: row.modelData.name; maximumLineCount: 1; color: row.fg; font.weight: row.selected ? Font.Medium : Font.Normal }
                Label {
                    width: parent.width
                    visible: !!text
                    text: row.modelData.comment ?? ""
                    color: row.selected ? row.fg : Theme.colors.fgVariant
                    font.pixelSize: 12
                }
            }
        }
    }
}
