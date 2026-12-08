-- Hyprland config (Lua, Hyprland 0.55+; 0.57 dropped hyprland.conf entirely).
-- Module names match CachyOS's cachyos-hypr-noctalia skel so a diff against
-- upstream stays readable. Noctalia provides the bar, launcher, notifications,
-- OSD, lock screen, idle, night light, wallpaper, polkit agent and session menu.
-- See https://wiki.hypr.land/configuring/

require("config.variables")
require("config.colors")
require("config.monitors")
require("config.autostart")
require("config.inputs")
require("config.decorations")
require("config.animations")
require("config.misc")
require("config.workspaces")
require("config.windowrules")
require("config.binds")
