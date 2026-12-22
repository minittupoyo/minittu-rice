import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Widgets
import qs.common

Panel {
    name: "wallpaper"
    panelWidth: 32 + 3 * 260 - 8

    content: Component {
        Column {
            spacing: 12

            Label { height: 24; leftPadding: 8; text: Globals.wallpaperDir.replace(Globals.home, "~"); font.pixelSize: 18; font.weight: Font.DemiBold; color: Theme.colors.primary }

            Flow {
                width: parent.width
                spacing: 4

                Repeater {
                    model: Globals.transitions

                    Rectangle {
                        id: chip
                        required property string modelData
                        readonly property bool current: Globals.transition === modelData

                        width: name.implicitWidth + 24
                        height: 32
                        radius: press.pressed ? 6 : current ? 10 : 16
                        color: current ? Theme.colors.primary : Theme.colors.secondaryContainer
                        Behavior on radius { Spatial { fast: true } }
                        Behavior on color { Effects {} }

                        Label {
                            id: name
                            anchors.centerIn: parent
                            text: chip.modelData
                            font.pixelSize: 13
                            color: chip.current ? Theme.colors.primaryFg : Theme.colors.secondaryContainerFg
                        }
                        MouseArea {
                            id: press
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Globals.transition = chip.modelData
                        }
                    }
                }
            }

            GridView {
                id: grid
                readonly property int gap: 8
                width: parent.width + gap
                height: Math.min(3, Math.max(1, Math.ceil(count / 3))) * cellHeight - gap
                cellWidth: 260
                cellHeight: 136 + gap
                clip: true
                focus: true

                model: FolderListModel {
                    folder: "file://" + Globals.wallpaperDir
                    nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp"]
                    showDirs: false
                    caseSensitive: false
                }

                delegate: Item {
                    id: cell
                    required property string filePath
                    width: grid.cellWidth
                    height: grid.cellHeight

                    readonly property bool current: Globals.wallpaper === filePath
                    readonly property real corner: pick.pressed ? 12 : current ? 30 : 24

                    // 切り抜きに枠線を持たせると内側がジャギーになるため別に描く
                    Rectangle {
                        anchors.fill: frame
                        radius: cell.corner
                        color: "transparent"
                        border.width: cell.current ? 3 : 0
                        border.color: Theme.colors.primary
                        Behavior on radius { Spatial {} }
                        Behavior on border.width { NumberAnimation { duration: 200 } }
                    }

                    Item {
                        id: frame
                        anchors.fill: parent
                        anchors.rightMargin: grid.gap
                        anchors.bottomMargin: grid.gap

                        ClippingRectangle {
                            anchors.fill: parent
                            anchors.margins: cell.current ? 6 : 0
                            Behavior on anchors.margins { Spatial { fast: true } }
                            radius: cell.current ? Math.max(0, cell.corner - 6) : cell.corner
                            color: Theme.colors.surfaceContainerHighest
                            Behavior on radius { Spatial {} }

                            Image {
                                anchors.fill: parent
                                source: "file://" + cell.filePath
                                sourceSize: Qt.size(488, 272)
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                            }
                            MouseArea {
                                id: pick
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: mouse => {
                                    const p = mapToItem(null, mouse.x, mouse.y)
                                    Globals.applyTheme(cell.filePath, Globals.mode, Qt.point(p.x + Globals.panelScreen.x, p.y + Globals.panelScreen.y))
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
