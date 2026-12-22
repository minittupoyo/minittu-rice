local ok, colors = pcall(dofile, os.getenv("HOME") .. "/.local/state/minittu-rice/colors.lua")
if not ok then
    colors = { primary = "rgba(545a92ff)", tertiary = "rgba(79536aff)", inactive = "rgba(c7c5d0aa)" }
end

hl.config({
    general = {
        gaps_in     = 4,
        gaps_out    = { top = 8, right = 12, bottom = 12, left = 12 },
        border_size = 3,
        col = {
            active_border   = colors.primary,
            inactive_border = colors.inactive,
        },
        layout = "dwindle",
    },
    decoration = {
        rounding       = 12,
        rounding_power = 2,
        shadow = { enabled = true, range = 18, render_power = 3, color = 0x33000000 },
        blur   = { enabled = true, size = 10, passes = 3, vibrancy = 0.17 },
    },
    animations = { enabled = true },
    dwindle    = { preserve_split = true },
    misc       = { force_default_wallpaper = 0, disable_hyprland_logo = true, allow_session_lock_restore = true },
})

-- M3 Expressiveのモーション
hl.curve("spatial",     { type = "bezier", points = { { 0.38, 1.21 }, { 0.22, 1 } } })
hl.curve("spatialFast", { type = "bezier", points = { { 0.42, 1.67 }, { 0.21, 0.9 } } })
hl.curve("effects",     { type = "bezier", points = { { 0.34, 0.8 },  { 0.34, 1 } } })

hl.animation({ leaf = "global",     enabled = true, speed = 5,   bezier = "effects" })
hl.animation({ leaf = "border",     enabled = true, speed = 2,   bezier = "effects" })
hl.animation({ leaf = "windows",    enabled = true, speed = 5,   bezier = "spatial" })
hl.animation({ leaf = "windowsIn",  enabled = true, speed = 3.5, bezier = "spatialFast", style = "popin 80%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 2,   bezier = "effects",     style = "popin 85%" })
hl.animation({ leaf = "fade",       enabled = true, speed = 2,   bezier = "effects" })
hl.animation({ leaf = "layers",     enabled = true, speed = 2,   bezier = "effects",     style = "fade" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 5,   bezier = "spatial",     style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 5, bezier = "spatial", style = "slidevert" })
