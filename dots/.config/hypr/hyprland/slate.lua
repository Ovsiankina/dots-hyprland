-- The colors of hyprshell on Hyprland, and the surge of the border on a change of workspace.
-- They are read from hyprshell's own config. `[colors] apply` there calls slate() after a change.

local CONFIG = os.getenv("HYPRSHELL_CONFIG")
    or (os.getenv("XDG_CONFIG_HOME") or os.getenv("HOME") .. "/.config") .. "/hyprshell/hyprshell.toml"

-- What hyprshell uses without colors of the user's own: docs/design/tokens/tokens.json
local STOCK = {
    day   = { accent = "6F1FD0", ground = "DFDEC0", slit = "CFCDAA" },
    night = { accent = "8A3FF0", ground = "17121F", slit = "43374F" },
}

local function colors()
    local own, section = {}, nil
    local file = io.open(CONFIG)
    for line in file and file:lines() or function() end do
        section = line:match("^%s*(%[.-%])") or section
        local key, value = line:match("^%s*([%w_]+)%s*=%s*(.*)")
        if section == "[colors]" and key then own[key] = value end
    end
    if file then file:close() end

    local stock = STOCK[(own.mode or ""):match("^[\"'](%a+)")] or STOCK.day
    local inks = {}
    for ink in (own.swirl or ""):gmatch("#(%x%x%x%x%x%x)") do inks[#inks + 1] = ink end
    return {
        accent = (own.accent or ""):match("#(%x%x%x%x%x%x)") or stock.accent,
        ground = stock.ground,
        slit = stock.slit,
        swirl_2 = inks[2] or "12B5CE",
    }
end

local function rgb(hex) return "rgb(" .. hex .. ")" end

-- Global: hyprshell calls it through `hyprctl eval`
function slate()
    local c = colors()
    hl.config({
        general = { col = { active_border = rgb(c.accent), inactive_border = rgb(c.slit) } },
        misc = { background_color = rgb(c.ground) },
    })
end

slate()

-- Hyprland does not send this event for a workspace another monitor already shows.
-- hyprshell's game mode turns `animations.enabled` off.
hl.on("workspace.active", function()
    if not hl.get_config("animations.enabled") then return end
    hl.config({ general = { col = { active_border = rgb(colors().swirl_2) } } })
    hl.timer(slate, { timeout = 160, type = "oneshot" })
end)
