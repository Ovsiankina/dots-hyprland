-- Ported from hyprland/execs.conf
-- `exec-once` -> run once at compositor start via the "hyprland.start" event.
-- hl.exec_cmd runs through /bin/sh -c, so `~`, `&`, `&&` and quoting behave as before.

hl.on("hyprland.start", function()
    -- Bar, wallpaper
    hl.exec_cmd("~/.config/hypr/hyprland/scripts/start_geoclue_agent.sh")
    hl.exec_cmd("hyprshell")
    -- Quickshell, the shell before it (its files stay in ~/.config/quickshell). One of the two, never both:
    -- hl.exec_cmd("qs -c ii &")
    hl.exec_cmd("hyprsunset --identity") -- night light and gamma of the control menu; Quickshell started it itself
    hl.exec_cmd("~/.config/hypr/custom/scripts/__restore_video_wallpaper.sh")

    -- Core components (authentication, lock screen, notification daemon)
    hl.exec_cmd("gnome-keyring-daemon --start --components=secrets")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("dbus-update-activation-environment --all")
    hl.exec_cmd("sleep 1 && dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP") -- Some fix idk

    -- Audio
    hl.exec_cmd("easyeffects --hide-window --service-mode")

    -- Clipboard: history
    -- hl.exec_cmd("wl-paste --watch cliphist store &")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")

    -- Cursor
    hl.exec_cmd("hyprctl setcursor Bibata-Modern-Classic 24")

    -- Fix dock pinned apps not launching properly (https://github.com/end-4/dots-hyprland/issues/2200)
    -- This causes https://github.com/end-4/dots-hyprland/issues/2427
    -- hl.exec_cmd("sleep 3.5 && hyprctl reload && sleep 0.5 && touch ~/.config/quickshell/ii/shell.qml")
end)
