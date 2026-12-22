import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.common

Scope {
    Panel { name: "launcher"; panelWidth: 560; content: Component { LauncherView {} } }
    Panel { name: "clipboard"; panelWidth: 560; content: Component { LauncherView { clipboard: true } } }
}
