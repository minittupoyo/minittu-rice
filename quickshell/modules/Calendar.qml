import QtQuick
import QtQuick.Controls
import Quickshell
import qs.common

Panel {
    name: "calendar"
    panelWidth: 332
    placement: "right"

    content: Component {
        Column {
            id: view
            spacing: 8
            property date today: new Date()
            property int month: today.getMonth()
            property int year: today.getFullYear()

            function shift(step) {
                const d = new Date(year, month + step, 1)
                month = d.getMonth()
                year = d.getFullYear()
            }

            Item {
                width: parent.width
                height: 48
                Label {
                    anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter }
                    text: `${view.year}年${view.month + 1}月`
                    font.pixelSize: 24
                    font.variableAxes: Theme.rounded
                    font.weight: Font.DemiBold
                    color: Theme.colors.primary
                }
                Row {
                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                    spacing: 2
                    IconButton { icon: "chevron_left"; background: Theme.colors.secondaryContainer; foreground: Theme.colors.secondaryContainerFg; onClicked: view.shift(-1) }
                    IconButton { icon: "chevron_right"; background: Theme.colors.secondaryContainer; foreground: Theme.colors.secondaryContainerFg; onClicked: view.shift(1) }
                }
            }

            DayOfWeekRow {
                width: parent.width
                locale: Qt.locale("ja_JP")
                delegate: Label {
                    required property string shortName
                    text: shortName
                    horizontalAlignment: Text.AlignHCenter
                    color: Theme.colors.fgVariant
                    font.pixelSize: 11
                }
            }

            MonthGrid {
                width: parent.width
                month: view.month
                year: view.year
                locale: Qt.locale("ja_JP")
                delegate: Item {
                    required property var model
                    readonly property bool isToday: model.date.toDateString() === view.today.toDateString()
                    implicitWidth: 42
                    implicitHeight: 38
                    MaterialShape {
                        anchors.centerIn: parent
                        width: 40
                        height: 40
                        visible: parent.isToday
                        color: Theme.colors.primary
                    }
                    Label {
                        anchors.centerIn: parent
                        text: parent.model.day
                        font.weight: parent.isToday ? Font.DemiBold : Font.Normal
                        color: parent.isToday ? Theme.colors.primaryFg
                             : parent.model.month === view.month ? Theme.colors.fg : Theme.colors.outlineVariant
                    }
                }
            }
        }
    }
}
