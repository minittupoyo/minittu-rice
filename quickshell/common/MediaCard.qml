import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root
    readonly property var player: Globals.player

    implicitHeight: 120
    radius: 28
    visible: !!root.player?.trackTitle
    color: Theme.colors.tertiaryContainer

    Timer {
        running: root.player?.isPlaying ?? false
        interval: 1000
        repeat: true
        onTriggered: root.player.positionChanged()
    }

    AlbumArt {
        id: art
        anchors { left: parent.left; top: parent.top; margins: 16 }
        width: 56
        height: 56
        radius: 18
        source: root.player?.trackArtUrl ?? ""
    }
    Column {
        anchors { left: art.available ? art.right : parent.left; leftMargin: art.available ? 12 : 16; right: playButton.left; rightMargin: 12; verticalCenter: playButton.verticalCenter }
        Label { width: parent.width; text: root.player?.trackTitle ?? ""; font.pixelSize: 17; font.weight: Font.DemiBold; font.variableAxes: Theme.rounded; color: Theme.colors.tertiaryContainerFg }
        Label { width: parent.width; text: root.player?.trackArtist ?? ""; color: Theme.colors.tertiaryContainerFg }
    }
    IconButton {
        id: playButton
        anchors { right: parent.right; rightMargin: 16; top: parent.top; topMargin: 16 }
        implicitWidth: 56
        implicitHeight: 56
        size: 30
        filled: true
        square: root.player?.isPlaying ?? false
        icon: root.player?.isPlaying ? "pause" : "play_arrow"
        background: Theme.colors.tertiary
        foreground: Theme.colors.tertiaryFg
        onClicked: root.player.togglePlaying()
    }
    RowLayout {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 11; bottomMargin: 9 }
        IconButton { icon: "skip_previous"; filled: true; implicitWidth: 28; implicitHeight: 28; foreground: Theme.colors.tertiaryContainerFg; onClicked: root.player.previous() }
        WavyProgress {
            Layout.fillWidth: true
            wavy: root.player?.isPlaying ?? false
            value: root.player?.length > 0 ? root.player.position / root.player.length : 0
            seekable: !!root.player && root.player.canSeek && root.player.positionSupported && root.player.lengthSupported
            color: Theme.colors.tertiary
            trackColor: Qt.alpha(Theme.colors.tertiary, 0.3)
            onSeek: v => root.player.position = v * root.player.length
        }
        IconButton { icon: "skip_next"; filled: true; implicitWidth: 28; implicitHeight: 28; foreground: Theme.colors.tertiaryContainerFg; onClicked: root.player.next() }
    }
}
