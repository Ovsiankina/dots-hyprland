-- Put general config stuff here
-- Here's a list of every variable: https://wiki.hypr.land/configuring/core/config-options/
-- (Lua form: hl.config({ section = { option = value } }))

-- Custom reserved area (was `monitor=,addreserved, 0, 0, 0, 0`)
-- hl.monitor({ output = "", reserved_area = { top = 0, right = 0, bottom = 0, left = 0 } })

-- HDMI port: mirror display. To see device name, use `hyprctl monitors`

-- The focused window's border is hyprshell's accent.
-- Global: `[colors] apply` in hyprshell.toml calls it through `hyprctl eval` after a change
function accent_border()
    -- The colors in use are this machine's own; without any there, those of the shared file.
    local colors
    for _, name in ipairs({ "hyprshell.local.toml", "hyprshell.toml" }) do
        local file = io.open(os.getenv("HOME") .. "/.config/hyprshell/" .. name)
        local text = file and "\n" .. file:read("a") .. "\n[" or ""
        if file then file:close() end
        colors = colors or text:match("\n%[colors%](.-)\n%[") -- not the presets' accents
    end
    local accent = (colors or ""):match("\n%s*accent%s*=%s*[\"']#(%x%x%x%x%x%x)[\"']") or "6F1FD0" -- the design's own
    hl.config({ general = { col = { active_border = "rgb(" .. accent .. ")" } } })
end

accent_border()
