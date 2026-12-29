-- Ported from hyprland/general.conf

-- Gestures
hl.gesture({ fingers = 3, direction = "swipe", action = "move" })
hl.gesture({ fingers = 3, direction = "pinch", action = "float" })
hl.gesture({ fingers = 4, direction = "horizontal", action = "workspace" })
hl.gesture({ fingers = 4, direction = "up",
    action = function() hl.dispatch(hl.dsp.exec_cmd("hyprshellctl run")) end })

hl.config({
    gestures = {
        workspace_swipe_distance = 700,
        workspace_swipe_cancel_ratio = 0.2,
        workspace_swipe_min_speed_to_force = 5,
        workspace_swipe_direction_lock = true,
        workspace_swipe_direction_lock_threshold = 10,
        workspace_swipe_create_new = true,
    },

    general = {
        -- Gaps and border
        gaps_in = 3,
        gaps_out = 6,
        gaps_workspaces = 50,

        border_size = 1,
        resize_on_border = true,

        no_focus_fallback = true,

        allow_tearing = true, -- This just allows the `immediate` window rule to work

        snap = {
            enabled = true,
            window_gap = 4,
            monitor_gap = 5,
            respect_gaps = true,
        },
    },

    dwindle = {
        preserve_split = true,
        smart_split = false,
        smart_resizing = false,
        -- precise_mouse_move = true,
    },

    decoration = {
        -- 2 = circle, higher = squircle, 4 = very obvious squircle
        -- Clear squircles look really off; we use only extra .4 here to make the rounding feel more continuous
        rounding_power = 2,
        rounding = 18,

        -- The design is flat: no blur, no shadows
        blur = { enabled = false },
        shadow = { enabled = false },

        -- Dim
        dim_inactive = true,
        dim_strength = 0.05,
        dim_special = 0.2,
    },

    animations = {
        enabled = true,
    },
})

-- hyprshell's four curves (docs/design/starter/motion.rs), defined before the animations that use them
hl.curve("fast", { type = "bezier", points = { { 0.12, 0.8 },  { 0.2, 1 } } })
hl.curve("slow", { type = "bezier", points = { { 0.35, 0.55 }, { 0.2, 1 } } })
hl.curve("out",  { type = "bezier", points = { { 0.5, 0 },     { 0.9, 0.5 } } })
hl.curve("shut", { type = "bezier", points = { { 0.5, 0 },     { 0.6, 1 } } })

-- A speed of 1 is 100 ms. What you use is fast, what you look at is slow.
-- windows
hl.animation({ leaf = "windowsIn",   enabled = true, speed = 2, bezier = "fast", style = "popin 90%" })
hl.animation({ leaf = "fadeIn",      enabled = true, speed = 2, bezier = "fast" })
hl.animation({ leaf = "windowsOut",  enabled = true, speed = 1, bezier = "out",  style = "popin 95%" })
hl.animation({ leaf = "fadeOut",     enabled = true, speed = 1, bezier = "out" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 2, bezier = "fast", style = "slide" })
hl.animation({ leaf = "border",      enabled = true, speed = 4, bezier = "slow" })
-- layers of other programs; hyprshell moves its own
hl.animation({ leaf = "layersIn",      enabled = true, speed = 2, bezier = "fast", style = "popin 95%" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 1, bezier = "out",  style = "popin 95%" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = 1, bezier = "fast" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1, bezier = "out" })
-- workspaces: the old one shuts, the new one slides in over it. The border surges with it, see slate.lua
hl.animation({ leaf = "workspacesIn",  enabled = true, speed = 4.2, bezier = "slow", style = "slidefade 25%" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 2,   bezier = "shut", style = "slidefade 25%" })
hl.animation({ leaf = "specialWorkspaceIn",  enabled = true, speed = 2.8, bezier = "fast", style = "slidevert" })
hl.animation({ leaf = "specialWorkspaceOut", enabled = true, speed = 1,   bezier = "out",  style = "slidevert" })
-- zoom
hl.animation({ leaf = "zoomFactor", enabled = true, speed = 3, bezier = "fast" })

hl.config({
    input = {
        kb_layout = "us_qwerty-fr",
        kb_options = "caps:escape",

        numlock_by_default = true,
        repeat_delay = 250,
        repeat_rate = 35,
        follow_mouse = 0,
        off_window_axis_events = 2,

        touchpad = {
            natural_scroll = false,
            disable_while_typing = true,
            clickfinger_behavior = true,
            scroll_factor = 0.7,
        },
    },

    misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        vrr = 2, -- fullscreen-only: DP-2 is QD-OLED, VRR during desktop use (typing etc) causes visible flicker
        mouse_move_enables_dpms = true,
        key_press_enables_dpms = true,
        animate_manual_resizes = false,
        animate_mouse_windowdragging = false,
        enable_swallow = false,
        swallow_regex = "(foot|kitty|allacritty|Alacritty)",
        on_focus_under_fullscreen = 2,
        allow_session_lock_restore = true,
        session_lock_xray = true,
        initial_workspace_tracking = false,
        focus_on_activate = true,
    },

    binds = {
        scroll_event_delay = 0,
        hide_special_on_workspace_change = true,
    },

    cursor = {
        zoom_factor = 1,
        zoom_rigid = false,
        zoom_disable_aa = true,
        persistent_warps = true,
        warp_on_change_workspace = 0,
        hotspot_padding = 1,
        hide_on_touch = true,
        hide_on_key_press = true,
    },

    xwayland = {
        force_zero_scaling = true,
    },
})
