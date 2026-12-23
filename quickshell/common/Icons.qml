pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Qtは起動後に追加されたアイコンを検索できないため自前で走査する
Singleton {
    id: root

    property var found: ({})

    function path(name, fallback) {
        if (name?.startsWith("/")) return "file://" + name
        const themed = name ? Quickshell.iconPath(name, true) : ""
        if (themed) return themed
        if (found[name]) return "file://" + found[name]
        return fallback ? Quickshell.iconPath(fallback) : ""
    }

    Process {
        id: scan
        running: true
        command: ["sh", "-c", 'dirs=${XDG_DATA_HOME:-$HOME/.local/share}:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}; IFS=:; for d in $dirs; do find "$d/icons/hicolor" "$d/pixmaps" -name "*.png" -o -name "*.svg" 2>/dev/null; done']
        stdout: StdioCollector {
            onStreamFinished: {
                const size = p => p.endsWith(".svg") ? Infinity : parseInt(p.match(/\/(\d+)x\d+/)?.[1] ?? 0)
                const next = {}
                for (const p of text.split("\n").filter(Boolean)) {
                    const name = p.slice(p.lastIndexOf("/") + 1, -4)
                    if (!next[name] || size(p) > size(next[name])) next[name] = p
                }
                root.found = next
            }
        }
    }

    Connections {
        target: DesktopEntries
        function onApplicationsChanged() { scan.running = true }
    }
}
