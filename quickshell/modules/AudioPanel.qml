import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import qs.common

Panel {
    id: panel
    name: "audio"
    panelWidth: 520
    placement: "right"

    content: Component {
        Column {
            id: view
            spacing: 12

            property string tab: "apps"
            // 切り替えの途中は前のタブを表示する
            property string page: "apps"
            property bool switching: false
            readonly property var tabs: ["apps", "output", "input", "devices"]
            onTabChanged: switchPage.restart()
            property bool showHidden: false
            property var cards: []
            property string expandedCard: ""

            // 常駐して無音を流し続けるアプリは既定で隠す
            readonly property var hiddenApps: ["Sound Keeper"]
            readonly property var nodes: Pipewire.nodes.values
            readonly property var sinks: nodes.filter(n => n.audio && n.isSink && !n.isStream)
            readonly property var sources: nodes.filter(n => n.audio && !n.isSink && !n.isStream)
            readonly property var streams: nodes.filter(n => n.type === PwNodeType.AudioOutStream)
            readonly property var apps: streams.filter(n => showHidden || !hiddenApps.includes(n.properties["application.name"]))

            function label(node) { return node.nickname || node.description || node.name }

            PwObjectTracker { objects: [...view.sinks, ...view.sources, ...view.streams] }

            Process {
                id: listCards
                running: true
                command: ["pactl", "-f", "json", "list", "cards"]
                stdout: StdioCollector { onStreamFinished: view.cards = JSON.parse(text || "[]") }
            }
            Process {
                id: setProfile
                onExited: listCards.running = true
            }

            component Chip: Rectangle {
                id: chip
                property string label
                property bool on: false
                signal clicked()

                width: Math.min(chipLabel.implicitWidth + 28, 240)
                height: 32
                radius: press.pressed ? 8 : on ? 10 : 16
                color: on ? Theme.colors.primary : Theme.colors.surfaceContainerHighest
                Behavior on radius { Spatial { fast: true } }
                Behavior on color { Effects {} }

                Label { id: chipLabel; anchors.centerIn: parent; width: Math.min(implicitWidth, parent.width - 24); text: chip.label; color: chip.on ? Theme.colors.primaryFg : Theme.colors.fg; font.weight: Font.Medium; font.pixelSize: 13 }
                MouseArea { id: press; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: chip.clicked() }
            }

            component Meter: Rectangle {
                id: meter
                property var node
                height: 4
                radius: 2
                color: Theme.colors.surfaceContainerHighest

                PwNodePeakMonitor { id: monitor; node: meter.node }
                Rectangle {
                    // 小さい音も見えるように3乗根で伸ばす
                    width: parent.width * Math.min(1, Math.cbrt(monitor.peak))
                    height: parent.height
                    radius: parent.radius
                    color: Theme.colors.tertiary
                    Behavior on width { NumberAnimation { duration: 80 } }
                }
            }

            component Volume: Column {
                id: volume
                property var node
                property string icon: "volume_up"
                property string mutedIcon: "volume_off"
                readonly property bool muted: node?.audio.muted ?? false
                spacing: 4

                Row {
                    spacing: 8
                    Slider {
                        width: volume.width - 104
                        trackHeight: 32
                        value: volume.node?.audio.volume ?? 0
                        icon: volume.muted ? volume.mutedIcon : volume.icon
                        onMoved: v => volume.node.audio.volume = v
                    }
                    Label { width: 40; anchors.verticalCenter: parent.verticalCenter; horizontalAlignment: Text.AlignRight; font.features: ({ "tnum": 1 }); text: Math.round((volume.node?.audio.volume ?? 0) * 100) + "%" }
                    IconButton {
                        anchors.verticalCenter: parent.verticalCenter
                        square: volume.muted
                        icon: volume.muted ? volume.mutedIcon : volume.icon
                        background: volume.muted ? Theme.colors.errorContainer : Theme.colors.surfaceContainerHighest
                        foreground: volume.muted ? Theme.colors.errorContainerFg : Theme.colors.fg
                        onClicked: volume.node.audio.muted = !volume.muted
                    }
                }
                Meter { width: volume.width - 104; node: volume.node }
            }

            component Device: Rectangle {
                id: device
                required property var node
                property bool current: false
                property string icon
                property string mutedIcon
                signal selected()

                // 左右の2chだけバランスを出す
                readonly property var volumes: node.audio?.volumes ?? []
                readonly property real peakVolume: volumes.length ? Math.max(...volumes) : 0
                readonly property real balance: volumes.length !== 2 || peakVolume === 0 ? 0 : (volumes[1] - volumes[0]) / peakVolume

                function setBalance(value) {
                    const b = Math.abs(value) < 0.05 ? 0 : value
                    node.audio.volumes = [peakVolume * Math.min(1, 1 - b), peakVolume * Math.min(1, 1 + b)]
                }

                width: view.width
                height: column.implicitHeight + 24
                radius: 24
                color: Theme.colors.surfaceContainerLow

                Column {
                    id: column
                    anchors.centerIn: parent
                    width: parent.width - 24
                    spacing: 8

                    Item {
                        width: parent.width
                        height: 32
                        Label { anchors { left: parent.left; leftMargin: 4; right: choose.left; rightMargin: 8; verticalCenter: parent.verticalCenter } text: device.node.description || device.node.name; font.weight: Font.Medium }
                        Chip {
                            id: choose
                            anchors.right: parent.right
                            label: device.current ? "既定" : "既定にする"
                            on: device.current
                            onClicked: device.selected()
                        }
                    }

                    Volume { width: parent.width; node: device.node; icon: device.icon; mutedIcon: device.mutedIcon }

                    Row {
                        spacing: 8
                        visible: device.volumes.length === 2
                        Label { width: 16; anchors.verticalCenter: parent.verticalCenter; text: "L"; color: Theme.colors.fgVariant }
                        Slider {
                            width: column.width - 104
                            trackHeight: 12
                            centered: true
                            value: (device.balance + 1) / 2
                            onMoved: v => device.setBalance(v * 2 - 1)
                        }
                        Label { width: 16; anchors.verticalCenter: parent.verticalCenter; text: "R"; color: Theme.colors.fgVariant }
                        Chip { label: "中央"; anchors.verticalCenter: parent.verticalCenter; onClicked: device.setBalance(0) }
                    }
                }
            }

            Label { x: 8; text: "オーディオ設定"; font.pixelSize: 18; font.weight: Font.DemiBold; font.variableAxes: Theme.rounded }

            Row {
                spacing: 4
                Repeater {
                    model: [["apps", "アプリ"], ["output", "出力"], ["input", "入力"], ["devices", "デバイス"]]
                    Chip {
                        required property var modelData
                        width: (view.width - 12) / 4
                        label: modelData[1]
                        on: view.tab === modelData[0]
                        onClicked: view.tab = modelData[0]
                    }
                }
            }

            Flickable {
                id: body
                width: parent.width
                height: Math.min(contentHeight, 560)
                contentHeight: pages.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                // カード展開の動きと重ならないようにタブ切り替え時だけ使う
                Behavior on height { enabled: view.switching; Spatial { fast: true } }

                Loader {
                    id: pages
                    property int direction: 1
                    width: parent.width
                    sourceComponent: view.page === "apps" ? appsPage : view.page === "output" ? outputPage : view.page === "input" ? inputPage : devicesPage
                }

                SequentialAnimation {
                    id: switchPage
                    NumberAnimation { target: pages; property: "opacity"; to: 0; duration: 90 }
                    ScriptAction {
                        script: {
                            pages.direction = view.tabs.indexOf(view.tab) > view.tabs.indexOf(view.page) ? 1 : -1
                            view.switching = true
                            settle.restart()
                            body.contentY = 0
                            view.page = view.tab
                        }
                    }
                    ParallelAnimation {
                        Spatial { target: pages; property: "x"; from: pages.direction * 40; to: 0; fast: true }
                        NumberAnimation { target: pages; property: "opacity"; to: 1; duration: 180 }
                    }
                }
                Timer { id: settle; interval: 400; onTriggered: view.switching = false }
            }

            Component {
                id: appsPage
                Column {
                    spacing: 6

                    Label { visible: view.apps.length === 0; text: "再生中のアプリはありません"; leftPadding: 8; color: Theme.colors.fgVariant }

                    Repeater {
                        model: view.apps

                        Rectangle {
                            id: app
                            required property var modelData
                            readonly property var props: modelData.properties
                            readonly property string appName: props["application.name"] || modelData.name
                            readonly property string iconPath: Quickshell.iconPath(props["application.icon-name"] || DesktopEntries.heuristicLookup(appName)?.icon || props["application.process.binary"] || "", true)
                            readonly property var target: Pipewire.linkGroups.values.find(l => l.source === modelData)?.target ?? null

                            width: view.width
                            height: column.implicitHeight + 24
                            radius: 24
                            color: Theme.colors.surfaceContainerLow

                            Column {
                                id: column
                                anchors.centerIn: parent
                                width: parent.width - 24
                                spacing: 8

                                Row {
                                    spacing: 10
                                    Image { visible: app.iconPath !== ""; source: app.iconPath; width: 28; height: 28; sourceSize: Qt.size(56, 56) }
                                    Icon { visible: app.iconPath === ""; text: "graphic_eq"; size: 28; color: Theme.colors.primary }
                                    Column {
                                        width: column.width - 38
                                        anchors.verticalCenter: parent.verticalCenter
                                        Label { width: parent.width; text: app.appName; font.weight: Font.Medium }
                                        Label { width: parent.width; visible: !!text && text !== app.appName; text: app.props["media.name"] ?? ""; font.pixelSize: 12; color: Theme.colors.fgVariant }
                                    }
                                }

                                Volume { width: parent.width; node: app.modelData }

                                Flow {
                                    width: parent.width
                                    spacing: 4
                                    visible: view.sinks.length > 1
                                    Repeater {
                                        model: view.sinks
                                        Chip {
                                            required property var modelData
                                            label: view.label(modelData)
                                            on: app.target === modelData
                                            onClicked: Quickshell.execDetached(["pactl", "move-sink-input", String(app.props["object.serial"]), modelData.name])
                                        }
                                    }
                                    Chip {
                                        label: "既定に戻す"
                                        onClicked: Quickshell.execDetached(["sh", "-c", 'pw-metadata -d "$1" target.object; pw-metadata -d "$1" target.node', "sh", String(app.modelData.id)])
                                    }
                                }
                            }
                        }
                    }

                    Chip {
                        visible: view.streams.some(n => view.hiddenApps.includes(n.properties["application.name"]))
                        label: view.showHidden ? "常駐アプリを隠す" : "常駐アプリを表示"
                        onClicked: view.showHidden = !view.showHidden
                    }
                }
            }

            Component {
                id: outputPage
                Column {
                    spacing: 6
                    Repeater {
                        model: view.sinks
                        Device {
                            required property var modelData
                            node: modelData
                            current: modelData === Pipewire.defaultAudioSink
                            icon: "volume_up"
                            mutedIcon: "volume_off"
                            onSelected: Pipewire.preferredDefaultAudioSink = modelData
                        }
                    }
                }
            }

            Component {
                id: inputPage
                Column {
                    spacing: 6
                    Label { visible: view.sources.length === 0; text: "入力デバイスはありません"; leftPadding: 8; color: Theme.colors.fgVariant }
                    Repeater {
                        model: view.sources
                        Device {
                            required property var modelData
                            node: modelData
                            current: modelData === Pipewire.defaultAudioSource
                            icon: "mic"
                            mutedIcon: "mic_off"
                            onSelected: Pipewire.preferredDefaultAudioSource = modelData
                        }
                    }
                }
            }

            Component {
                id: devicesPage
                Column {
                    spacing: 6
                    Repeater {
                        // 再読み込みで作り直さないように件数をモデルにする
                        model: view.cards.length

                        Rectangle {
                            id: card
                            required property int index
                            readonly property var info: view.cards[index]
                            readonly property bool expanded: view.expandedCard === info.name
                            readonly property var profiles: Object.entries(info.profiles)
                                .filter(([key, p]) => p.available || key === info.active_profile)
                                .sort((a, b) => b[1].priority - a[1].priority)
                            property real openness: expanded ? 1 : 0
                            Behavior on openness { Spatial {} }

                            width: view.width
                            height: header.height + 24 + Math.max(0, openness) * (list.implicitHeight + 8)
                            radius: expanded ? 28 : 24
                            color: expanded ? Theme.colors.surfaceContainerHigh : Theme.colors.surfaceContainerLow
                            Behavior on radius { Spatial { fast: true } }
                            Behavior on color { Effects {} }

                            Item {
                                id: header
                                x: 12
                                y: 12
                                width: parent.width - 24
                                height: 44

                                Rectangle {
                                    id: badge
                                    width: 44
                                    height: 44
                                    radius: headerArea.pressed ? 10 : card.expanded ? 14 : 22
                                    color: card.expanded ? Theme.colors.primary : Theme.colors.secondaryContainer
                                    Behavior on radius { Spatial { fast: true } }
                                    Behavior on color { Effects {} }

                                    Icon {
                                        anchors.centerIn: parent
                                        text: card.info.active_profile.startsWith("input:") ? "mic" : card.info.active_profile.includes("hdmi") ? "tv" : "speaker"
                                        filled: card.expanded
                                        color: card.expanded ? Theme.colors.primaryFg : Theme.colors.secondaryContainerFg
                                    }
                                }
                                Column {
                                    anchors { left: badge.right; leftMargin: 12; right: arrow.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
                                    Label { width: parent.width; text: card.info.properties["device.description"] ?? card.info.name; font.weight: Font.Medium }
                                    Label { width: parent.width; text: card.info.profiles[card.info.active_profile]?.description ?? card.info.active_profile; font.pixelSize: 12; color: Theme.colors.fgVariant }
                                }
                                Icon {
                                    id: arrow
                                    anchors { right: parent.right; rightMargin: 4; verticalCenter: parent.verticalCenter }
                                    text: "expand_more"
                                    rotation: card.expanded ? 180 : 0
                                    Behavior on rotation { Spatial {} }
                                }
                                MouseArea { id: headerArea; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: view.expandedCard = card.expanded ? "" : card.info.name }
                            }

                            Item {
                                x: 12
                                anchors { top: header.bottom; topMargin: 8; bottom: parent.bottom; bottomMargin: 12 }
                                width: header.width
                                clip: true
                                visible: card.openness > 0

                                Column {
                                    id: list
                                    width: parent.width
                                    spacing: 2

                                    Repeater {
                                        model: card.profiles.length

                                        Rectangle {
                                            id: profile
                                            required property int index
                                            readonly property var entry: card.profiles[index]
                                            readonly property bool current: entry[0] === card.info.active_profile
                                            readonly property color fg: current ? Theme.colors.primaryFg : Theme.colors.fg
                                            readonly property real outer: current || profileArea.pressed ? 20 : 16
                                            readonly property real topCorner: current ? 20 : index === 0 ? outer : 6
                                            readonly property real bottomCorner: current ? 20 : index === card.profiles.length - 1 ? outer : 6
                                            // 上から順に現れる
                                            property real shown: card.expanded ? 1 : 0
                                            Behavior on shown {
                                                SequentialAnimation {
                                                    PauseAnimation { duration: card.expanded ? Math.min(profile.index, 8) * 30 : 0 }
                                                    NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
                                                }
                                            }

                                            width: list.width
                                            height: 40
                                            opacity: shown
                                            transform: Translate { y: (1 - profile.shown) * -12 }
                                            topLeftRadius: topCorner
                                            topRightRadius: topCorner
                                            bottomLeftRadius: bottomCorner
                                            bottomRightRadius: bottomCorner
                                            color: current ? Theme.colors.primary : Theme.colors.surface
                                            Behavior on topLeftRadius { Spatial { fast: true } }
                                            Behavior on topRightRadius { Spatial { fast: true } }
                                            Behavior on bottomLeftRadius { Spatial { fast: true } }
                                            Behavior on bottomRightRadius { Spatial { fast: true } }
                                            Behavior on color { Effects {} }

                                            Rectangle {
                                                anchors.fill: parent
                                                topLeftRadius: parent.topLeftRadius
                                                topRightRadius: parent.topRightRadius
                                                bottomLeftRadius: parent.bottomLeftRadius
                                                bottomRightRadius: parent.bottomRightRadius
                                                color: profile.fg
                                                opacity: profileArea.pressed ? 0.12 : profileArea.containsMouse ? 0.08 : 0
                                                Behavior on opacity { NumberAnimation { duration: 150 } }
                                            }
                                            Icon {
                                                anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter }
                                                text: "check"
                                                size: 18
                                                color: profile.fg
                                                scale: profile.current ? 1 : 0
                                                Behavior on scale { Spatial { fast: true } }
                                            }
                                            Label {
                                                anchors { left: parent.left; leftMargin: profile.current ? 42 : 14; right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
                                                text: profile.entry[1].description
                                                color: profile.fg
                                                font.pixelSize: 13
                                                font.weight: profile.current ? Font.Medium : Font.Normal
                                                Behavior on anchors.leftMargin { Spatial { fast: true } }
                                            }
                                            MouseArea {
                                                id: profileArea
                                                anchors.fill: parent
                                                hoverEnabled: true
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: {
                                                    setProfile.command = ["pactl", "set-card-profile", card.info.name, profile.entry[0]]
                                                    setProfile.running = true
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
