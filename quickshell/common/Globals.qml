pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Services.Mpris

Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property string stateDir: home + "/.local/state/minittu-rice"
    readonly property string repoDir: home + "/minittu-rice"
    readonly property string wallpaperDir: home + "/Pictures/Wallpapers"

    property string panel: ""
    property var panelScreen: null
    property bool locked: false

    property alias wallpaper: state.wallpaper
    property alias mode: state.mode
    property alias dnd: state.dnd
    property alias usage: state.usage
    property alias transition: state.transition
    property alias pinned: state.pinned

    readonly property var transitions: ["random", "fade", "left", "right", "top", "bottom", "wipe", "wave", "grow", "center", "any", "outer", "none"]
    // 全画面で同じ切り替えになるようにここで決める
    property var plan: ({ type: "fade", x: 0.5, y: 0.5, origin: null })

    function planTransition(origin) {
        const effects = transitions.slice(1, -1)
        const type = transition === "random" ? effects[Math.floor(Math.random() * effects.length)] : transition
        const any = type === "any"
        plan = {
            type: type,
            x: any ? Math.random() : 0.5,
            y: any ? Math.random() : 0.5,
            origin: type === "grow" || type === "outer" ? origin ?? null : null
        }
    }

    // 一時停止しても直前に再生したプレーヤーを表示し続ける
    readonly property var playing: Mpris.players.values.find(p => p.isPlaying) ?? null
    property var lastPlayed: null
    onPlayingChanged: if (playing) lastPlayed = playing
    readonly property var player: playing
        ?? (Mpris.players.values.includes(lastPlayed) ? lastPlayed : null)
        ?? Mpris.players.values.find(p => p.trackTitle) ?? null

    function focusedScreen() {
        const name = Hyprland.focusedMonitor?.name
        return Quickshell.screens.find(s => s.name === name) ?? Quickshell.screens[0]
    }

    function toggle(name, screen) {
        if (panel === name) {
            panel = ""
            return
        }
        panelScreen = screen ?? focusedScreen()
        panel = name
    }

    function countUsage(id) {
        const next = Object.assign({}, usage)
        next[id] = (next[id] ?? 0) + 1
        usage = next
    }

    function launch(entry) {
        if (!entry) return
        countUsage(entry.id)
        if (entry.runInTerminal) Quickshell.execDetached(["kitty", "-e", ...entry.command])
        else entry.execute()
    }

    function togglePin(id) {
        pinned = pinned.includes(id) ? pinned.filter(p => p !== id) : [...pinned, id]
    }

    function movePin(id, target) {
        const from = pinned.indexOf(id)
        const to = pinned.indexOf(target)
        if (from < 0 || to < 0 || from === to) return
        const next = pinned.filter(p => p !== id)
        next.splice(to, 0, id)
        pinned = next
    }

    function applyTheme(path, nextMode, origin) {
        if (path !== wallpaper) planTransition(origin)
        wallpaper = path
        mode = nextMode
        Quickshell.execDetached([repoDir + "/scripts/theme.sh", path, nextMode])
    }

    FileView {
        path: root.stateDir + "/state.json"
        blockLoading: true
        printErrors: false
        onAdapterUpdated: writeAdapter()

        JsonAdapter {
            id: state
            property string wallpaper: ""
            property string mode: "light"
            property bool dnd: false
            property var usage: ({})
            property string transition: "random"
            property var pinned: ["helium", "kitty", "dev.noctalia.luciole"]
        }
    }
}
