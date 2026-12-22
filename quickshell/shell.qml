//@ pragma UseQApplication
//@ pragma IconTheme Adwaita
import Quickshell
import Quickshell.Io
import qs.common
import qs.modules

ShellRoot {
    Variants {
        model: Quickshell.screens
        Scope {
            id: perScreen
            required property var modelData
            Wallpaper { screen: perScreen.modelData }
            Bar { screen: perScreen.modelData }
            Dock { screen: perScreen.modelData }
        }
    }

    Launcher {}
    ControlCenter {}
    AudioPanel {}
    Calendar {}
    Session {}
    WallpaperPicker {}
    NotificationPopups {}
    Osd {}
    Lock {}
    Polkit {}

    IpcHandler {
        target: "panel"
        function toggle(name: string): void { Globals.toggle(name) }
        function close(): void { Globals.panel = "" }
    }
}
