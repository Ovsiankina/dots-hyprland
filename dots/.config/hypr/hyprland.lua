-- This file requires other files in `hyprland` and `custom` folders
-- You wanna add your stuff in files in `custom`
-- (Lua port of hyprland.conf; Hyprland 0.57.1 only loads this file.)

-- The old `exec = hyprctl dispatch submap global` + `submap = global` lines (required for
-- catchall to work, and for any keybind to work at all) are handled inside
-- hyprland/keybinds.lua: it defines submap "global" and enters it on config.reloaded.

-- Environment variables
require("hyprland.env")
-- require("custom.env")

-- Defaults
require("hyprland.execs")
-- require("hyprland.monitors")
require("hyprland.general")
require("hyprland.rules")
require("hyprland.colors")
require("hyprland.slate") -- after colors: hyprshell's colors win over matugen's
require("hyprland.keybinds")

-- Custom
require("custom.execs")
require("custom.general")
require("custom.rules")
require("custom.keybinds")

-- nwg-displays support (optional files, nwg-displays writes them)
pcall(require, "workspaces")
pcall(require, "monitors")
