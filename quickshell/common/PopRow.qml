import QtQuick

// 項目の追加と削除が動く横並び
ListView {
    orientation: ListView.Horizontal
    interactive: false
    implicitWidth: contentWidth
    implicitHeight: 36
    // 幅が内容に追従するため全項目を常に生成する
    cacheBuffer: 10000
    Behavior on implicitWidth { Spatial { fast: true } }

    component Shift: Transition {
        Spatial { property: "x"; fast: true }
        NumberAnimation { properties: "scale,opacity"; to: 1; duration: 150 }
    }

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
