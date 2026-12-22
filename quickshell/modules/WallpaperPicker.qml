import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Widgets
import qs.common

Panel {
    name: "wallpaper"
    panelWidth: 32 + 3 * 256

    content: Component {
        Column {
            spacing: 12

            Label { leftPadding: 8; text: Globals.wallpaperDir.replace(Globals.home, "~"); font.pixelSize: 18; font.weight: Font.DemiBold; color: Theme.colors.primary }

            GridView {
                id: grid
                readonly property int gap: 8
                width: parent.width + gap
                height: Math.min(3, Math.max(1, Math.ceil(count / 3))) * cellHeight - gap
                cellWidth: width / 3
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

                    ClippingRectangle {
                        anchors.fill: parent
                        anchors.rightMargin: grid.gap
                        anchors.bottomMargin: grid.gap
                        readonly property bool current: Globals.wallpaper === cell.filePath
                        radius: pick.pressed ? 12 : current ? 56 : 24
                        color: Theme.colors.surfaceContainerHighest
                        Behavior on radius { Spatial {} }
                        border.width: current ? 5 : 0
                        border.color: Theme.colors.primary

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
                            onClicked: Globals.applyTheme(cell.filePath, Globals.mode)
                        }
                    }
                }
            }
        }
    }
}
