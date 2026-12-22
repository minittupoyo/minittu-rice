import QtQuick

// 項目の追加と削除が動く横並び
Item {
    id: root
    property alias model: list.model
    property alias delegate: list.delegate
    property alias spacing: list.spacing

    implicitWidth: list.contentWidth
    implicitHeight: 36
    Behavior on implicitWidth { Spatial { fast: true } }

    component Shift: Transition {
        Spatial { property: "x"; fast: true }
        NumberAnimation { properties: "scale,opacity"; to: 1; duration: 150 }
    }

    ListView {
        id: list
        // 幅を内容に合わせると削除の動きが打ち切られるため固定する
        width: 4096
        height: parent.height
        orientation: ListView.Horizontal
        interactive: false

        add: Transition {
            Spatial { property: "scale"; from: 0; to: 1; fast: true }
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 150 }
        }
        remove: Transition {
            NumberAnimation { properties: "scale,opacity"; to: 0; duration: 150 }
        }
        displaced: Shift {}
        move: Shift {}
    }
}
