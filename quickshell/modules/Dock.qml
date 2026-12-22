import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Widgets
import qs.common

PanelWindow {
    id: dock

    readonly property int tileSize: 48
    readonly property int padding: 8

    anchors { bottom: true; left: true; right: true }
    // ツールチップとメニューの分も確保し、入力はmaskで絞る
    implicitHeight: 640
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "rice-dock"
    mask: Region {
        Region { item: hit }
        Region { item: dock.menuOpen ? menu : null }
    }

    // アプリIDごとのウィンドウ
    readonly property var windows: {
        DesktopEntries.applications.values
        const groups = {}
        for (const w of ToplevelManager.toplevels.values) {
            if (!w.appId) continue
            const id = DesktopEntries.heuristicLookup(w.appId)?.id ?? w.appId
            groups[id] = [...(groups[id] ?? []), w]
        }
        return groups
    }
    readonly property var apps: {
        DesktopEntries.applications.values
        const pinned = Globals.pinned.filter(id => DesktopEntries.byId(id))
        return [...pinned, ...Object.keys(windows).filter(id => !pinned.includes(id))]
    }

    readonly property var workspace: Hyprland.monitorFor(screen)?.activeWorkspace ?? null
    readonly property bool empty: (workspace?.toplevels.values.length ?? 0) === 0
    property bool revealed: false
    readonly property bool shown: apps.length > 0 && (empty || revealed || menuOpen)

    property string menuApp: ""
    property bool menuOpen: false
    property real menuCenter: 0
    readonly property var menuItems: {
        const entry = DesktopEntries.byId(menuApp)
        const open = windows[menuApp] ?? []
        const items = open.map(w => ({ icon: "web_asset", label: w.title || w.appId, current: w.activated, run: () => w.activate() }))
        if (entry) {
            items.push({ icon: "add", label: open.length ? "新しく開く" : "開く", run: () => Globals.launch(entry) })
            for (const action of entry.actions)
                items.push({ icon: "arrow_forward", label: action.name, run: () => action.execute() })
            const pinned = Globals.pinned.includes(menuApp)
            const id = menuApp
            items.push({ icon: pinned ? "keep_off" : "keep", label: pinned ? "固定を解除" : "固定", run: () => Globals.togglePin(id) })
        }
        if (open.length)
            items.push({ icon: "close", label: open.length > 1 ? "すべて閉じる" : "閉じる", run: () => open.forEach(w => w.close()) })
        return items
    }
    onMenuItemsChanged: if (menuItems.length === 0) menuOpen = false

    function click(id) {
        const open = windows[id] ?? []
        if (open.length === 0) Globals.launch(DesktopEntries.byId(id))
        else open[(open.findIndex(w => w.activated) + 1) % open.length].activate()
    }

    HyprlandFocusGrab {
        windows: [dock]
        active: dock.menuOpen
        onCleared: dock.menuOpen = false
    }

    // 隠れている間は画面下端の細い帯だけが反応する
    Item {
        id: hit
        anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter }
        width: zone.width
        height: dock.shown ? zone.height : 2
    }

    Item {
        id: zone
        anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter }
        width: surface.width
        height: surface.height + Theme.barMargin

        HoverHandler { id: hover }
        Timer {
            running: hover.hovered !== dock.revealed
            interval: hover.hovered ? 120 : 400
            onTriggered: dock.revealed = hover.hovered
        }
    }

    Rectangle {
        id: surface
        parent: zone
        anchors.horizontalCenter: parent.horizontalCenter
        y: zone.height
        width: row.implicitWidth + dock.padding * 2
        height: dock.tileSize + dock.padding * 2
        radius: 24
        color: Theme.colors.surfaceContainer
        visible: y < zone.height

        states: State {
            name: "shown"
            when: dock.shown
            PropertyChanges { surface.y: 0 }
        }
        transitions: [
            Transition { to: "shown"; Spatial { property: "y"; fast: true } },
            Transition { from: "shown"; NumberAnimation { property: "y"; duration: 250; easing.type: Easing.InOutCubic } }
        ]

        PopRow {
            id: row
            anchors.centerIn: parent
            implicitHeight: dock.tileSize
            spacing: 4
            model: ScriptModel { values: dock.apps }

            delegate: Rectangle {
                id: tile
                required property string modelData
                readonly property var entry: DesktopEntries.byId(modelData)
                readonly property var open: dock.windows[modelData] ?? []
                readonly property bool current: open.some(w => w.activated)

                width: dock.tileSize
                height: dock.tileSize
                radius: area.pressed ? 10 : 16
                color: current ? Theme.colors.secondaryContainer
                     : Qt.alpha(Theme.colors.fg, area.containsMouse ? 0.08 : 0)
                Behavior on radius { Spatial { fast: true } }
                Behavior on color { Effects {} }

                IconImage {
                    anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 5 }
                    implicitSize: 32
                    source: Quickshell.iconPath(tile.entry?.icon || tile.modelData, "application-x-executable")
                    scale: area.pressed ? 0.9 : area.containsMouse ? 1.1 : 1
                    Behavior on scale { Spatial { fast: true } }
                }

                Row {
                    anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 3 }
                    spacing: 3
                    Repeater {
                        model: Math.min(3, tile.open.length)
                        Rectangle {
                            required property int index
                            width: tile.current && index === 0 ? 12 : 4
                            height: 4
                            radius: 2
                            color: tile.current ? Theme.colors.primary : Theme.colors.outline
                            Behavior on width { Spatial { fast: true } }
                            Behavior on color { Effects {} }
                        }
                    }
                }

                MouseArea {
                    id: area
                    property real startX: 0
                    property bool dragged: false
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

                    onPressed: mouse => {
                        startX = mapToItem(row, mouse.x, 0).x
                        dragged = false
                    }
                    // 固定したアプリはドラッグで並べ替える
                    onPositionChanged: mouse => {
                        if (!(pressedButtons & Qt.LeftButton)) return
                        const x = mapToItem(row, mouse.x, 0).x
                        if (Math.abs(x - startX) > 8) dragged = true
                        if (dragged) Globals.movePin(tile.modelData, dock.apps[Math.floor(x / (dock.tileSize + row.spacing))])
                    }
                    onClicked: mouse => {
                        if (dragged) return
                        const wasOpen = dock.menuOpen && dock.menuApp === tile.modelData
                        dock.menuOpen = false
                        if (mouse.button === Qt.LeftButton) dock.click(tile.modelData)
                        else if (mouse.button === Qt.MiddleButton) Globals.launch(tile.entry)
                        else if (!wasOpen) {
                            dock.menuApp = tile.modelData
                            dock.menuCenter = mapToItem(null, width / 2, 0).x
                            dock.menuOpen = true
                        }
                    }
                }

                Rectangle {
                    readonly property bool shown: area.containsMouse && !area.pressed && !dock.menuOpen
                    anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.top; bottomMargin: dock.padding + 8 }
                    width: name.implicitWidth + 24
                    height: 32
                    radius: 16
                    color: Theme.colors.surfaceContainerHighest
                    opacity: shown ? 1 : 0
                    scale: shown ? 1 : 0.85
                    visible: opacity > 0
                    Behavior on opacity { NumberAnimation { duration: 150 } }
                    Behavior on scale { Spatial { fast: true } }

                    Label {
                        id: name
                        anchors.centerIn: parent
                        text: tile.entry?.name ?? tile.modelData
                        font.pixelSize: 13
                        font.weight: Font.Medium
                    }
                }
            }
        }
    }

    Rectangle {
        id: menu
        x: Math.max(12, Math.min(dock.width - width - 12, dock.menuCenter - width / 2))
        anchors { bottom: parent.bottom; bottomMargin: surface.height + Theme.barMargin * 2 }
        width: 280
        height: list.implicitHeight + 16
        radius: 24
        color: Theme.colors.surfaceContainer
        transformOrigin: Item.Bottom
        opacity: dock.menuOpen ? 1 : 0
        scale: dock.menuOpen ? 1 : 0.85
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: 150 } }
        Behavior on scale { Spatial { fast: true } }

        Column {
            id: list
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 8 }
            spacing: 2

            Repeater {
                model: dock.menuItems

                Rectangle {
                    id: item
                    required property var modelData
                    readonly property color fg: modelData.current ? Theme.colors.secondaryContainerFg : Theme.colors.fg
                    width: list.width
                    height: 40
                    radius: itemArea.pressed ? 10 : 16
                    color: modelData.current ? Theme.colors.secondaryContainer
                         : Qt.alpha(Theme.colors.fg, itemArea.containsMouse ? 0.08 : 0)
                    Behavior on radius { Spatial { fast: true } }
                    Behavior on color { Effects {} }

                    Icon {
                        id: glyph
                        anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
                        text: item.modelData.icon
                        color: item.fg
                    }
                    Label {
                        anchors { left: glyph.right; leftMargin: 10; right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
                        text: item.modelData.label
                        maximumLineCount: 1
                        color: item.fg
                    }
                    MouseArea {
                        id: itemArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            const run = item.modelData.run
                            dock.menuOpen = false
                            run()
                        }
                    }
                }
            }
        }
    }
}
