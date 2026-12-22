import QtQuick

// 出入りと詰め直しが動く縦並びの一覧
ListView {
    id: list
    spacing: 4
    interactive: contentHeight > height

    component Enter: Transition {
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 200 }
        Spatial { property: "x"; from: list.width; to: 0 }
    }
    component Shift: Transition {
        id: shift
        property int delay: 0
        // 途中で割り込まれた出現を完了させる
        NumberAnimation { property: "opacity"; to: 1; duration: 200 }
        Spatial { property: "x"; to: 0 }
        SequentialAnimation {
            PauseAnimation { duration: shift.delay }
            Spatial { property: "y"; fast: true }
        }
    }

    populate: Enter {}
    add: Enter {}
    remove: Transition {
        NumberAnimation { property: "opacity"; to: 0; duration: 200 }
        NumberAnimation { property: "x"; to: list.width; duration: 200; easing.type: Easing.OutCubic }
    }
    addDisplaced: Shift {}
    // 消える項目と重ならないように少し待つ
    removeDisplaced: Shift { delay: 140 }
}
