hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

hl.window_rule({ name = "suppress-maximize-events", match = { class = ".*" }, suppress_event = "maximize" })

hl.window_rule({
    name  = "fix-xwayland-drags",
    match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})

hl.layer_rule({ match = { namespace = "^rice-(panel|polkit|osd)$" }, no_anim = true })
