-- Lua port of hyprland/keybinds.conf (Hyprland 0.57.1).
-- The shell is hyprshell (~/.config/hyprshell); its keys call `hyprshellctl`. `hyprshellctl keys` lists every bind.
-- NOTE: keybinds.conf stays on disk untouched, with the keys of Quickshell: only Quickshell's cheatsheet reads it.
--
-- `-- [hidden]` and `-- #!` were for Quickshell's cheatsheet. hyprshell's shows the lines with `-- [hyprshell]`.
--
-- Old hyprland.conf header (ported here):
--   exec = hyprctl dispatch submap global # DO NOT REMOVE THIS OR YOU WON'T BE ABLE TO USE ANY KEYBIND
--   submap = global # This is required for catchall to work
-- -> every bind lives inside hl.define_submap("global", ...), and the "global" submap is entered on load
--    (see the hl.on(...) calls at the bottom of this file).

local function exec(cmd) return hl.dsp.exec_cmd(cmd) end
-- A command of hyprshell. `fallback` runs when hyprshell does not.
local function shell(cmd, fallback) return exec("hyprshellctl " .. cmd .. (fallback and " || " .. fallback or "")) end

hl.define_submap("global", function()

-- ===== hyprshell =====
-- Every key of the shell. A line that ends in `-- [hyprshell]` is shown on the card "keys" of the game menu
-- (SUPER + G), with its description, or with the words behind the tag. Keys without the tag do the same as another one.

-- Menus
hl.bind("SUPER + P", shell("run", "pkill fuzzel || fuzzel"), { description = "Run: apps, commands, sums, web" }) -- [hyprshell]
hl.bind("SUPER + Tab", shell("run"), { description = "Run, with the workspaces", long_press = true }) -- [hyprshell]
hl.bind("SUPER + V", shell("clipboard"), { description = "Clipboard history" }) -- [hyprshell]
hl.bind("SUPER + E", shell("emoji"), { description = "Emoji" }) -- [hyprshell]
hl.bind("SUPER + Period", shell("emoji", "~/.config/hypr/hyprland/scripts/fuzzel-emoji.sh copy"), { description = "Emoji" })
hl.bind("SUPER + A", shell("ask"), { description = "Ask" }) -- [hyprshell]
hl.bind("SUPER + B", shell("ask"), { description = "Ask" })
hl.bind("SUPER + O", shell("ask"), { description = "Ask" })
hl.bind("SUPER + N", shell("control"), { description = "Control menu" }) -- [hyprshell]
hl.bind("SUPER + G", shell("game"), { description = "Game menu" }) -- [hyprshell]
hl.bind("SUPER + K", shell("keyboard"), { description = "On-screen keyboard" }) -- [hyprshell]
hl.bind("CTRL + SUPER + T", shell("wallpaper"), { description = "Wallpaper menu" }) -- [hyprshell]
hl.bind("CTRL + SUPER + ALT + T", shell("wallpaper random"), { description = "Random wallpaper" }) -- [hyprshell]
hl.bind("SUPER + M", shell("quit", "wlogout -p layer-shell"), { description = "Quit menu" }) -- [hyprshell]
hl.bind("CTRL + ALT + Delete", shell("quit", "wlogout -p layer-shell"), { description = "Quit menu" })
hl.bind("SUPER + Slash", exec("kitty sh -c 'hyprshellctl keys | less'"), { description = "List of all keybinds" }) -- [hyprshell]

-- Parts of the screen
hl.bind("SUPER + SHIFT + S", shell("snip", "hyprshot --freeze --clipboard-only --mode region --silent"), { description = "Picture of a part of the screen" }) -- [hyprshell]
hl.bind("SUPER + SHIFT + D", shell("snip edit"), { description = "Part of the screen into Pinta" }) -- [hyprshell]
hl.bind("SUPER + SHIFT + A", shell("snip ask", "~/.config/hypr/hyprland/scripts/snip_to_search.sh"), { description = "Ask about a part of the screen" }) -- [hyprshell]
hl.bind("SUPER + SHIFT + T", shell("ocr"), { description = "Copy the text of a part of the screen" }) -- [hyprshell]
hl.bind("SUPER + SHIFT + U", shell("ocr translate"), { description = "Translate a part of the screen" }) -- [hyprshell]
hl.bind("SUPER + SHIFT + R", shell("record"), { locked = true, description = "Video of a part of the screen, again to stop" }) -- [hyprshell]
hl.bind("SUPER + SHIFT + V", shell("record sound"), { locked = true, description = "Video with sound, again to stop" }) -- [hyprshell]

-- The shell itself
hl.bind("SUPER + ALT + L", shell("lock"), { description = "Lock" }) -- [hyprshell]
hl.bind("SUPER + J", shell("toggle"), { description = "Show or hide the shell" }) -- [hyprshell]
hl.bind("CTRL + SUPER + R", shell("restart", "hyprshell"), { description = "Restart the shell" }) -- [hyprshell]
-- Holding Super shows the bar that hides by itself
hl.bind("Super_L", shell("peek on"), { ignore_mods = true, transparent = true }) -- [hyprshell] Hold to show the bar
hl.bind("Super_L", shell("peek off"), { ignore_mods = true, transparent = true, release = true })
hl.bind("Super_R", shell("peek on"), { ignore_mods = true, transparent = true })
hl.bind("Super_R", shell("peek off"), { ignore_mods = true, transparent = true, release = true })
hl.bind("XF86MonBrightnessUp", shell("light up", "brightnessctl s 5%+"), { locked = true, repeating = true }) -- [hyprshell] Brighter
hl.bind("XF86MonBrightnessDown", shell("light down", "brightnessctl s 5%-"), { locked = true, repeating = true }) -- [hyprshell] Darker
-- On the release: before that Hyprland still has the old state
hl.bind("Caps_Lock", shell("caps"), { release = true, transparent = true, ignore_mods = true })

-- ===== Hyprland and programs =====

-- Basic window operations
hl.bind("SUPER + F", hl.dsp.window.float({ action = "toggle" }))
hl.bind("SUPER + SHIFT + C", exec("hyprpicker -a"))

-- Window resizing (hjkl with SHIFT)
hl.bind("SUPER + SHIFT + l", hl.dsp.window.resize({ x = 30, y = 0, relative = true }), { repeating = true })
hl.bind("SUPER + SHIFT + h", hl.dsp.window.resize({ x = -30, y = 0, relative = true }), { repeating = true })
hl.bind("SUPER + SHIFT + k", hl.dsp.window.resize({ x = 0, y = -30, relative = true }), { repeating = true })
hl.bind("SUPER + SHIFT + j", hl.dsp.window.resize({ x = 0, y = 30, relative = true }), { repeating = true })

-- Workspace switching (numeric keys)
hl.bind("SUPER + 1", hl.dsp.focus({ workspace = 1 }))
hl.bind("SUPER + 2", hl.dsp.focus({ workspace = 2 }))
hl.bind("SUPER + 3", hl.dsp.focus({ workspace = 3 }))
hl.bind("SUPER + 4", hl.dsp.focus({ workspace = 4 }))
hl.bind("SUPER + 5", hl.dsp.focus({ workspace = 5 }))
hl.bind("SUPER + 6", hl.dsp.focus({ workspace = 6 }))
hl.bind("SUPER + 7", hl.dsp.focus({ workspace = 7 }))
hl.bind("SUPER + 8", hl.dsp.focus({ workspace = 8 }))
hl.bind("SUPER + 9", hl.dsp.focus({ workspace = 9 }))
hl.bind("SUPER + 0", hl.dsp.focus({ workspace = 10 }))

-- Move to workspace (SHIFT+numeric)
hl.bind("SUPER + SHIFT + 1", hl.dsp.window.move({ workspace = 1 }))
hl.bind("SUPER + SHIFT + 2", hl.dsp.window.move({ workspace = 2 }))
hl.bind("SUPER + SHIFT + 3", hl.dsp.window.move({ workspace = 3 }))
hl.bind("SUPER + SHIFT + 4", hl.dsp.window.move({ workspace = 4 }))
hl.bind("SUPER + SHIFT + 5", hl.dsp.window.move({ workspace = 5 }))
hl.bind("SUPER + SHIFT + 6", hl.dsp.window.move({ workspace = 6 }))
hl.bind("SUPER + SHIFT + 7", hl.dsp.window.move({ workspace = 7 }))
hl.bind("SUPER + SHIFT + 8", hl.dsp.window.move({ workspace = 8 }))
hl.bind("SUPER + SHIFT + 9", hl.dsp.window.move({ workspace = 9 }))
hl.bind("SUPER + SHIFT + 0", hl.dsp.window.move({ workspace = 10 }))

-- Group management
-- bind = SUPER,g,togglegroup
-- bind = SUPER,tab,changegroupactive

-- Utilities
hl.bind("CTRL + 1", exec("~/.config/hypr/scripts/swap-windows.sh"))
hl.bind("SUPER + h", hl.dsp.focus({ workspace = "-1" }))
hl.bind("SUPER + l", hl.dsp.focus({ workspace = "+1" }))
-- bind = Alt, Tab, cyclenext # [hidden] sus keybind
hl.bind("ALT + Tab", hl.dsp.window.bring_to_top()) -- [hidden] bring it to the top

-- ##! Sound
hl.bind("XF86AudioRaiseVolume", exec("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+ -l 1.5"), { locked = true, repeating = true }) -- [hidden]
hl.bind("XF86AudioLowerVolume", exec("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { locked = true, repeating = true }) -- [hidden]

hl.bind("XF86AudioMute", exec("wpctl set-mute @DEFAULT_SINK@ toggle"), { locked = true }) -- [hidden]
hl.bind("SUPER + SHIFT + M", exec("wpctl set-mute @DEFAULT_SINK@ toggle"), { locked = true, description = "Toggle mute" }) -- [hidden]
hl.bind("ALT + XF86AudioMute", exec("wpctl set-mute @DEFAULT_SOURCE@ toggle"), { locked = true }) -- [hidden]
hl.bind("XF86AudioMicMute", exec("wpctl set-mute @DEFAULT_SOURCE@ toggle"), { locked = true }) -- [hidden]
hl.bind("SUPER + ALT + M", exec("wpctl set-mute @DEFAULT_SOURCE@ toggle"), { locked = true, description = "Toggle mic" }) -- [hidden]

-- ##! Utilities
-- bind = Super+Shift, T,exec, qs -c $qsConfig ipc call TEST_ALIVE || pidof slurp || grim -g "$(slurp $SLURP_ARGS)" "/tmp/ocr_image.png" && tesseract "/tmp/ocr_image.png" stdout -l $(tesseract --list-langs | awk 'NR>1{print $1}' | tr '\\n' '+' | sed 's/\\+$/\\n/') | wl-copy && rm "/tmp/ocr_image.png" # [hidden]
-- Color picker
hl.bind("SUPER + SHIFT + C", exec("hyprpicker -a"), { description = "Color picker" }) -- Pick color (Hex) >> clipboard
-- Fullscreen screenshot
hl.bind("Print", exec("grim - | wl-copy"), { locked = true }) -- Screenshot >> clipboard
hl.bind("CTRL + Print", exec([[mkdir -p $(xdg-user-dir PICTURES)/Screenshots && grim $(xdg-user-dir PICTURES)/Screenshots/Screenshot_"$(date '+%Y-%m-%d_%H.%M.%S')".png]]), { locked = true, non_consuming = true }) -- Screenshot >> clipboard & file (file)
hl.bind("CTRL + Print", exec("grim - | wl-copy"), { locked = true, non_consuming = true }) -- [hidden] Screenshot >> clipboard & file (clipboard)
-- Recording stuff (hyprshell records, see the top)
-- bindl = Super+Shift, R, exec, qs -c $qsConfig ipc call TEST_ALIVE || ~/.config/quickshell/$qsConfig/scripts/videos/record.sh # [hidden] Record region (no sound) (fallback)
-- bindl = Super+Alt, R, global, quickshell:regionRecord # [hidden] Record region (no sound)
-- bindl = Super+Alt, R, exec, qs -c $qsConfig ipc call TEST_ALIVE || ~/.config/quickshell/$qsConfig/scripts/videos/record.sh # [hidden] Record region (no sound) (fallback)
-- bindl = Ctrl+Alt, R, exec, ~/.config/quickshell/$qsConfig/scripts/videos/record.sh --fullscreen # [hidden] Record screen (no sound)
-- AI
hl.bind("SUPER + SHIFT + ALT + mouse:273", exec("~/.config/hypr/hyprland/scripts/ai/primary-buffer-query.sh"), { description = "Generate AI summary for selected text" }) -- [hidden] AI summary for selected text

-- #!
-- ##! Window
-- Focusing
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true }) -- Move
hl.bind("SUPER + mouse:274", hl.dsp.window.drag(), { mouse = true }) -- [hidden]
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true }) -- Resize
-- #/# bind = Super, ←/↑/→/↓,, # Focus in direction
hl.bind("SUPER + Left", hl.dsp.focus({ direction = "left" })) -- [hidden]
hl.bind("SUPER + Right", hl.dsp.focus({ direction = "right" })) -- [hidden]
hl.bind("SUPER + Up", hl.dsp.focus({ direction = "up" })) -- [hidden]
hl.bind("SUPER + Down", hl.dsp.focus({ direction = "down" })) -- [hidden]
hl.bind("SUPER + BracketLeft", hl.dsp.focus({ direction = "left" })) -- [hidden]
hl.bind("SUPER + BracketRight", hl.dsp.focus({ direction = "right" })) -- [hidden]
-- #/# bind = Super+Shift, ←/↑/→/↓,, # Move in direction
-- Navigation (hjkl)
hl.bind("SUPER + CTRL + h", hl.dsp.focus({ direction = "left" }))
hl.bind("SUPER + CTRL + l", hl.dsp.focus({ direction = "right" }))
hl.bind("SUPER + CTRL + k", hl.dsp.focus({ direction = "up" }))
hl.bind("SUPER + CTRL + j", hl.dsp.focus({ direction = "down" }))
-- `hyprctl kill` (click-to-kill mode) still exists in 0.57.1 hyprctl, so it is kept as-is.
-- hl.dsp.window.kill() would instead SIGKILL the *active* window immediately (different behaviour).
hl.bind("SUPER + CTRL + Q", exec("hyprctl kill")) -- Forcefully zap a window
hl.bind("SUPER + s", hl.dsp.window.swap({ next = true }))
hl.bind("SUPER + SHIFT + Left", hl.dsp.window.move({ direction = "left" })) -- [hidden]
hl.bind("SUPER + SHIFT + Right", hl.dsp.window.move({ direction = "right" })) -- [hidden]
hl.bind("SUPER + SHIFT + Up", hl.dsp.window.move({ direction = "up" })) -- [hidden]
hl.bind("SUPER + SHIFT + Down", hl.dsp.window.move({ direction = "down" })) -- [hidden]
hl.bind("ALT + F4", hl.dsp.window.close()) -- [hidden] Close (Windows)
hl.bind("SUPER + Q", hl.dsp.window.close()) -- Close
hl.bind("SUPER + SHIFT + ALT + Q", exec("hyprctl kill")) -- Forcefully zap a window


-- Window split ratio
-- #/# binde = Super, ;/',, # Adjust split ratio
hl.bind("SUPER + Semicolon", hl.dsp.layout("splitratio -0.1"), { repeating = true }) -- [hidden]
hl.bind("SUPER + Apostrophe", hl.dsp.layout("splitratio +0.1"), { repeating = true }) -- [hidden]
-- Positioning mode
hl.bind("SUPER + ALT + Space", hl.dsp.window.float({ action = "toggle" })) -- Float/Tile
-- bind = Super, D, fullscreen, 1 # Maximize
-- bind = Super, F, fullscreen, 0 # Fullscreen
-- bind = Super+Alt, F, fullscreenstate, 0 3 # Fullscreen spoof
-- bind = Super, P, pin # Pin

-- #/# bind = Super+Alt, Hash,, # Send to workspace # (1, 2, 3,...)
-- We use raw keycodes because some keyboard layouts register number keys as different chars. The codes can be verified with `wev`
hl.bind("SUPER + ALT + code:10", exec("~/.config/hypr/hyprland/scripts/workspace_action.sh movetoworkspacesilent 1")) -- [hidden]
hl.bind("SUPER + ALT + code:11", exec("~/.config/hypr/hyprland/scripts/workspace_action.sh movetoworkspacesilent 2")) -- [hidden]
hl.bind("SUPER + ALT + code:12", exec("~/.config/hypr/hyprland/scripts/workspace_action.sh movetoworkspacesilent 3")) -- [hidden]
hl.bind("SUPER + ALT + code:13", exec("~/.config/hypr/hyprland/scripts/workspace_action.sh movetoworkspacesilent 4")) -- [hidden]
hl.bind("SUPER + ALT + code:14", exec("~/.config/hypr/hyprland/scripts/workspace_action.sh movetoworkspacesilent 5")) -- [hidden]
hl.bind("SUPER + ALT + code:15", exec("~/.config/hypr/hyprland/scripts/workspace_action.sh movetoworkspacesilent 6")) -- [hidden]
hl.bind("SUPER + ALT + code:16", exec("~/.config/hypr/hyprland/scripts/workspace_action.sh movetoworkspacesilent 7")) -- [hidden]
hl.bind("SUPER + ALT + code:17", exec("~/.config/hypr/hyprland/scripts/workspace_action.sh movetoworkspacesilent 8")) -- [hidden]
hl.bind("SUPER + ALT + code:18", exec("~/.config/hypr/hyprland/scripts/workspace_action.sh movetoworkspacesilent 9")) -- [hidden]
hl.bind("SUPER + ALT + code:19", exec("~/.config/hypr/hyprland/scripts/workspace_action.sh movetoworkspacesilent 10")) -- [hidden]
-- keypad numbers
hl.bind("SUPER + ALT + code:87", exec("~/.config/hypr/hyprland/scripts/workspace_action.sh movetoworkspacesilent 1")) -- [hidden]
hl.bind("SUPER + ALT + code:88", exec("~/.config/hypr/hyprland/scripts/workspace_action.sh movetoworkspacesilent 2")) -- [hidden]
hl.bind("SUPER + ALT + code:89", exec("~/.config/hypr/hyprland/scripts/workspace_action.sh movetoworkspacesilent 3")) -- [hidden]
hl.bind("SUPER + ALT + code:83", exec("~/.config/hypr/hyprland/scripts/workspace_action.sh movetoworkspacesilent 4")) -- [hidden]
hl.bind("SUPER + ALT + code:84", exec("~/.config/hypr/hyprland/scripts/workspace_action.sh movetoworkspacesilent 5")) -- [hidden]
hl.bind("SUPER + ALT + code:85", exec("~/.config/hypr/hyprland/scripts/workspace_action.sh movetoworkspacesilent 6")) -- [hidden]
hl.bind("SUPER + ALT + code:79", exec("~/.config/hypr/hyprland/scripts/workspace_action.sh movetoworkspacesilent 7")) -- [hidden]
hl.bind("SUPER + ALT + code:80", exec("~/.config/hypr/hyprland/scripts/workspace_action.sh movetoworkspacesilent 8")) -- [hidden]
hl.bind("SUPER + ALT + code:81", exec("~/.config/hypr/hyprland/scripts/workspace_action.sh movetoworkspacesilent 9")) -- [hidden]
hl.bind("SUPER + ALT + code:90", exec("~/.config/hypr/hyprland/scripts/workspace_action.sh movetoworkspacesilent 10")) -- [hidden]

-- # #/# bind = Super+Shift, Scroll ↑/↓,, # Send to workspace left/right
hl.bind("SUPER + SHIFT + mouse_down", hl.dsp.window.move({ workspace = "r-1" })) -- [hidden]
hl.bind("SUPER + SHIFT + mouse_up", hl.dsp.window.move({ workspace = "r+1" })) -- [hidden]
hl.bind("SUPER + ALT + mouse_down", hl.dsp.window.move({ workspace = "-1" })) -- [hidden]
hl.bind("SUPER + ALT + mouse_up", hl.dsp.window.move({ workspace = "+1" })) -- [hidden]

-- #/# bind = Super+Shift, Page_↑/↓,, # Send to workspace left/right
hl.bind("SUPER + ALT + Page_Down", hl.dsp.window.move({ workspace = "+1" })) -- [hidden]
hl.bind("SUPER + ALT + Page_Up", hl.dsp.window.move({ workspace = "-1" })) -- [hidden]
hl.bind("SUPER + SHIFT + Page_Down", hl.dsp.window.move({ workspace = "r+1" })) -- [hidden]
hl.bind("SUPER + SHIFT + Page_Up", hl.dsp.window.move({ workspace = "r-1" })) -- [hidden]
hl.bind("CTRL + SUPER + SHIFT + Right", hl.dsp.window.move({ workspace = "r+1" })) -- [hidden]
hl.bind("CTRL + SUPER + SHIFT + Left", hl.dsp.window.move({ workspace = "r-1" })) -- [hidden]

-- movetoworkspacesilent == window.move with follow = false (0.57.1 source; `silent` is not a key it reads)
hl.bind("SUPER + ALT + S", hl.dsp.window.move({ workspace = "special", follow = false })) -- Send to scratchpad

hl.bind("CTRL + SUPER + S", hl.dsp.workspace.toggle_special()) -- [hidden]

-- ##! Workspace
-- Switching
-- #/# bind = Super, Hash,, # Focus workspace # (1, 2, 3,...)
-- We use raw keycodes because some keyboard layouts register number keys as different chars. The codes can be verified with `wev`
hl.bind("SUPER + code:10", exec("~/.config/hypr/hyprland/scripts/workspace_action.sh workspace 1")) -- [hidden]
hl.bind("SUPER + code:11", exec("~/.config/hypr/hyprland/scripts/workspace_action.sh workspace 2")) -- [hidden]
hl.bind("SUPER + code:12", exec("~/.config/hypr/hyprland/scripts/workspace_action.sh workspace 3")) -- [hidden]
hl.bind("SUPER + code:13", exec("~/.config/hypr/hyprland/scripts/workspace_action.sh workspace 4")) -- [hidden]
hl.bind("SUPER + code:14", exec("~/.config/hypr/hyprland/scripts/workspace_action.sh workspace 5")) -- [hidden]
hl.bind("SUPER + code:15", exec("~/.config/hypr/hyprland/scripts/workspace_action.sh workspace 6")) -- [hidden]
hl.bind("SUPER + code:16", exec("~/.config/hypr/hyprland/scripts/workspace_action.sh workspace 7")) -- [hidden]
hl.bind("SUPER + code:17", exec("~/.config/hypr/hyprland/scripts/workspace_action.sh workspace 8")) -- [hidden]
hl.bind("SUPER + code:18", exec("~/.config/hypr/hyprland/scripts/workspace_action.sh workspace 9")) -- [hidden]
hl.bind("SUPER + code:19", exec("~/.config/hypr/hyprland/scripts/workspace_action.sh workspace 10")) -- [hidden]
-- keypad numbers
hl.bind("SUPER + code:87", exec("~/.config/hypr/hyprland/scripts/workspace_action.sh workspace 1"), { dont_inhibit = true }) -- [hidden]
hl.bind("SUPER + code:88", exec("~/.config/hypr/hyprland/scripts/workspace_action.sh workspace 2"), { dont_inhibit = true }) -- [hidden]
hl.bind("SUPER + code:89", exec("~/.config/hypr/hyprland/scripts/workspace_action.sh workspace 3"), { dont_inhibit = true }) -- [hidden]
hl.bind("SUPER + code:83", exec("~/.config/hypr/hyprland/scripts/workspace_action.sh workspace 4"), { dont_inhibit = true }) -- [hidden]
hl.bind("SUPER + code:84", exec("~/.config/hypr/hyprland/scripts/workspace_action.sh workspace 5"), { dont_inhibit = true }) -- [hidden]
hl.bind("SUPER + code:85", exec("~/.config/hypr/hyprland/scripts/workspace_action.sh workspace 6"), { dont_inhibit = true }) -- [hidden]
hl.bind("SUPER + code:79", exec("~/.config/hypr/hyprland/scripts/workspace_action.sh workspace 7"), { dont_inhibit = true }) -- [hidden]
hl.bind("SUPER + code:80", exec("~/.config/hypr/hyprland/scripts/workspace_action.sh workspace 8"), { dont_inhibit = true }) -- [hidden]
hl.bind("SUPER + code:81", exec("~/.config/hypr/hyprland/scripts/workspace_action.sh workspace 9"), { dont_inhibit = true }) -- [hidden]
hl.bind("SUPER + code:90", exec("~/.config/hypr/hyprland/scripts/workspace_action.sh workspace 10"), { dont_inhibit = true }) -- [hidden]

-- #/# bind = Ctrl+Super, ←/→,, # Focus left/right
hl.bind("CTRL + SUPER + Right", hl.dsp.focus({ workspace = "r+1" })) -- [hidden]
hl.bind("CTRL + SUPER + Left", hl.dsp.focus({ workspace = "r-1" })) -- [hidden]
-- #/# bind = Ctrl+Super+Alt, ←/→,, # [hidden] Focus busy left/right
hl.bind("CTRL + SUPER + ALT + Right", hl.dsp.focus({ workspace = "m+1" })) -- [hidden]
hl.bind("CTRL + SUPER + ALT + Left", hl.dsp.focus({ workspace = "m-1" })) -- [hidden]
-- #/# bind = Super, Page_↑/↓,, # Focus left/right
hl.bind("SUPER + Page_Down", hl.dsp.focus({ workspace = "+1" })) -- [hidden]
hl.bind("SUPER + Page_Up", hl.dsp.focus({ workspace = "-1" })) -- [hidden]
hl.bind("CTRL + SUPER + Page_Down", hl.dsp.focus({ workspace = "r+1" })) -- [hidden]
hl.bind("CTRL + SUPER + Page_Up", hl.dsp.focus({ workspace = "r-1" })) -- [hidden]
-- #/# bind = Super, Scroll ↑/↓,, # Focus left/right
hl.bind("SUPER + mouse_up", hl.dsp.focus({ workspace = "+1" })) -- [hidden]
hl.bind("SUPER + mouse_down", hl.dsp.focus({ workspace = "-1" })) -- [hidden]
hl.bind("CTRL + SUPER + mouse_up", hl.dsp.focus({ workspace = "r+1" })) -- [hidden]
hl.bind("CTRL + SUPER + mouse_down", hl.dsp.focus({ workspace = "r-1" })) -- [hidden]
-- ## Special
-- bind = Super, S, togglespecialworkspace, # Toggle scratchpad
hl.bind("SUPER + mouse:275", hl.dsp.workspace.toggle_special()) -- [hidden]
hl.bind("CTRL + SUPER + BracketLeft", hl.dsp.focus({ workspace = "-1" })) -- [hidden]
hl.bind("CTRL + SUPER + BracketRight", hl.dsp.focus({ workspace = "+1" })) -- [hidden]
hl.bind("CTRL + SUPER + Up", hl.dsp.focus({ workspace = "r-5" })) -- [hidden]
hl.bind("CTRL + SUPER + Down", hl.dsp.focus({ workspace = "r+5" })) -- [hidden]

-- ##! Virtual machines
hl.bind("SUPER + ALT + F1", function()
    hl.dispatch(exec("notify-send 'Entered Virtual Machine submap' 'Keybinds disabled. Hit Super+Alt+F1 to escape' -a 'Hyprland'"))
    hl.dispatch(hl.dsp.submap("virtual-machine"))
end) -- Disable keybinds
-- submap = virtual-machine
hl.define_submap("virtual-machine", function()
    hl.bind("SUPER + ALT + F1", function()
        hl.dispatch(exec("notify-send 'Exited Virtual Machine submap' 'Keybinds re-enabled' -a 'Hyprland'"))
        hl.dispatch(hl.dsp.submap("global"))
    end) -- [hidden]
end)
-- submap = global

-- #!
-- Testing
hl.bind("SUPER + ALT + f11", exec([=[bash -c 'RANDOM_IMAGE=$(find ~/Pictures -type f | grep -v -i "nipple" | grep -v -i "pussy" | shuf -n 1); ACTION=$(notify-send "Test notification with body image" "This notification should contain your user account <b>image</b> and <a href=\"https://discord.com/app\">Discord</a> <b>icon</b>. Oh and here is a random image in your Pictures folder: <img src=\"$RANDOM_IMAGE\" alt=\"Testing image\"/>" -a "Hyprland keybind" -p -h "string:image-path:/var/lib/AccountsService/icons/$USER" -t 6000 -i "discord" -A "openImage=Profile image" -A "action2=Open the random image" -A "action3=Useless button"); [[ $ACTION == *openImage ]] && xdg-open "/var/lib/AccountsService/icons/$USER"; [[ $ACTION == *action2 ]] && xdg-open \"$RANDOM_IMAGE\"']=])) -- [hidden]
hl.bind("SUPER + ALT + f12", exec([=[bash -c 'RANDOM_IMAGE=$(find ~/Pictures -type f | grep -v -i "nipple" | grep -v -i "pussy" | shuf -n 1); ACTION=$(notify-send "Test notification" "This notification should contain a random image in your <b>Pictures</b> folder and <a href=\"https://discord.com/app\">Discord</a> <b>icon</b>.\n<i>Flick right to dismiss!</i>" -a "Discord (fake)" -p -h "string:image-path:$RANDOM_IMAGE" -t 6000 -i "discord" -A "openImage=Profile image" -A "action2=Useless button"); [[ $ACTION == *openImage ]] && xdg-open "/var/lib/AccountsService/icons/$USER"']=])) -- [hidden]
hl.bind("SUPER + ALT + Equal", exec([[notify-send "Urgent notification" "Ah hell no" -u critical -a 'Hyprland keybind']])) -- [hidden]

-- ##! Session
-- bindld = Super+Shift, L, Suspend system, exec, systemctl suspend || loginctl suspend # Sleep
-- bindl=,switch:on:Lid Switch, exec, systemctl suspend || loginctl suspend # [hidden] Suspend when laptop lid is closed, uncomment if for whatever reason it's not the default behavior
hl.bind("CTRL + SHIFT + ALT + SUPER + Delete", exec("systemctl poweroff || loginctl poweroff"), { description = "Shutdown" }) -- [hidden] Power off

-- ##! Screen
-- Zoom
hl.bind("SUPER + Minus", exec("~/.config/hypr/hyprland/scripts/zoom.sh decrease 0.3"), { repeating = true }) -- Zoom out
hl.bind("SUPER + Equal", exec("~/.config/hypr/hyprland/scripts/zoom.sh increase 0.3"), { repeating = true }) -- Zoom in
-- Zoom with keypad
hl.bind("SUPER + code:82", exec("~/.config/hypr/hyprland/scripts/zoom.sh decrease 0.1"), { repeating = true })
hl.bind("SUPER + code:86", exec("~/.config/hypr/hyprland/scripts/zoom.sh increase 0.1"), { repeating = true })

-- ##! Media
hl.bind("SUPER + SHIFT + N", exec([[playerctl next || playerctl position `bc <<< "100 * $(playerctl metadata mpris:length) / 1000000 / 100"`]]), { locked = true }) -- Next track
hl.bind("XF86AudioNext", exec([[playerctl next || playerctl position `bc <<< "100 * $(playerctl metadata mpris:length) / 1000000 / 100"`]]), { locked = true }) -- [hidden]
hl.bind("XF86AudioPrev", exec("playerctl previous"), { locked = true }) -- [hidden]
hl.bind("SUPER + SHIFT + ALT + mouse:275", exec("playerctl previous")) -- [hidden]
hl.bind("SUPER + SHIFT + ALT + mouse:276", exec([[playerctl next || playerctl position `bc <<< "100 * $(playerctl metadata mpris:length) / 1000000 / 100"`]])) -- [hidden]
hl.bind("SUPER + SHIFT + B", exec("playerctl previous"), { locked = true }) -- Previous track
hl.bind("SUPER + SHIFT + P", exec("playerctl play-pause"), { locked = true }) -- Play/pause media
hl.bind("XF86AudioPlay", exec("playerctl play-pause"), { locked = true }) -- [hidden]
hl.bind("XF86AudioPause", exec("playerctl play-pause"), { locked = true }) -- [hidden]

-- ##! Apps
-- bind = Super, Return, exec, ~/.config/hypr/hyprland/scripts/launch_first_available.sh "${TERMINAL}" "kitty -1" "foot" "alacritty" "wezterm" "konsole" "kgx" "uxterm" "xterm" # Terminal
hl.bind("SUPER + Return", exec("${TERMINAL}")) -- Terminal
-- bind = Super, E, exec, dolphin # File explorer
hl.bind("SUPER + Z", exec("zen-browser")) -- Browser
hl.bind("SUPER + SHIFT + O", exec([[~/.config/hypr/hyprland/scripts/launch_first_available.sh "wps" "onlyoffice-desktopeditors" "libreoffice"]])) -- Office software
-- bind = Super, X, exec, ~/.config/hypr/hyprland/scripts/launch_first_available.sh "kate" "gnome-text-editor" "emacs" # Text editor
hl.bind("CTRL + SUPER + V", exec([[~/.config/hypr/hyprland/scripts/launch_first_available.sh "pavucontrol-qt" "pavucontrol"]])) -- Volume mixer
hl.bind("SUPER + SHIFT + Slash", exec([[XDG_CURRENT_DESKTOP=gnome ~/.config/hypr/hyprland/scripts/launch_first_available.sh "systemsettings" "gnome-control-center" "better-control"]])) -- Settings app
hl.bind("CTRL + SHIFT + Escape", exec([[~/.config/hypr/hyprland/scripts/launch_first_available.sh "gnome-system-monitor" "plasma-systemmonitor --page-name Processes" "command -v btop && kitty -1 fish -c btop"]])) -- Task manager

-- Auto-clicker toggle (ydotool)
hl.bind("CTRL + 2", exec("~/.local/bin/autoclick")) -- Toggle auto-clicker

-- Cursed stuff
-- ## Make window not amogus large
hl.bind("CTRL + SUPER + Backslash", hl.dsp.window.resize({ x = 640, y = 480 })) -- [hidden]

end) -- end of submap "global"

-- exec = hyprctl dispatch submap global # DO NOT REMOVE THIS OR YOU WON'T BE ABLE TO USE ANY KEYBIND
-- config.reloaded fires after every load (incl. the first); hyprland.start added as a safety net for first launch.
hl.on("config.reloaded", function() hl.dispatch(hl.dsp.submap("global")) end)
hl.on("hyprland.start", function() hl.dispatch(hl.dsp.submap("global")) end)
