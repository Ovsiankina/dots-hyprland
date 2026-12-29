-- The colors of hyprshell on Hyprland, and its swirl as the border: still, until the workspace changes.
-- They are read from hyprshell's own config. `[colors] apply` there calls slate() after a change.

local CONFIG = os.getenv("HYPRSHELL_CONFIG")
    or (os.getenv("XDG_CONFIG_HOME") or os.getenv("HOME") .. "/.config") .. "/hyprshell/hyprshell.toml"

-- What hyprshell uses without colors of the user's own: docs/design/tokens/tokens.json
local STOCK = {
    day   = { ground = "DFDEC0", slit = "CFCDAA" },
    night = { ground = "17121F", slit = "43374F" },
}
local INKS = { "6F1FD0", "12B5CE", "FFD91F", "ECE8CB" } -- most to least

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
    return { ground = stock.ground, slit = stock.slit, inks = #inks == 4 and inks or INKS }
end

local function rgb(hex) return "rgb(" .. hex .. ")" end

-- Half ink, half ground, so that the border stays quiet
local function muted(ink, ground)
    local mixed = ""
    for i = 1, 5, 2 do
        mixed = mixed .. ("%02X"):format((tonumber(ink:sub(i, i + 1), 16) + tonumber(ground:sub(i, i + 1), 16)) // 2)
    end
    return rgb(mixed)
end

local LAND_MS = 420 -- the slide of `workspaces` in general.lua: a turn during it is not seen
local STEP_MS, STEPS = 42, 24 -- the 24 frames per second of the swirl, for 1 s
local c, angle, left = nil, 45, 0

local function paint()
    local ink = {}
    for i = 1, 4 do ink[i] = muted(c.inks[i], c.ground) end
    local a, b, d, e = table.unpack(ink)
    -- An ink twice in a row is a band of it. Hyprland takes ten colors at most.
    hl.config({ general = { col = { active_border = { colors = { a, a, a, b, b, d, d, e, a, a }, angle = angle } } } })
end

-- Global: hyprshell calls it through `hyprctl eval`
function slate()
    c = colors()
    hl.config({
        general = { col = { inactive_border = rgb(c.slit) } },
        misc = { background_color = rgb(c.ground) },
    })
    paint()
end

slate()

-- Fast at first, then it settles
local function turn()
    angle = (angle + left // 2 + 1) % 360
    left = left - 1
    paint()
    if left > 0 then hl.timer(turn, { timeout = STEP_MS, type = "oneshot" }) end
end

-- Hyprland does not send this event for a workspace another monitor already shows.
-- hyprshell's game mode turns `animations.enabled` off.
hl.on("workspace.active", function()
    if not hl.get_config("animations.enabled") then return end
    local turning = left > 0
    left = STEPS
    if turning then return end
    c = colors() -- a change of the inks alone does not run `apply`
    hl.timer(turn, { timeout = LAND_MS, type = "oneshot" })
end)
