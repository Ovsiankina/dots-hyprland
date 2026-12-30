-- You can make apps auto-start here
-- Relevant Hyprland wiki section: https://wiki.hypr.land/configuring/core/autostart/
-- (exec-once == inside hl.on("hyprland.start", function() ... end))

-- Input method
-- hl.on("hyprland.start", function()
--     hl.exec_cmd("fcitx5")
-- end)

hl.on("hyprland.start", function()
    hl.exec_cmd("spotify", { workspace = "7 silent" })
end)
