-- Keybindings. Muscle memory from the Omarchy days is kept; actions that used
-- walker, mako, swayosd, hypridle and friends now go to Noctalia's IPC.
-- `hyprctl binds` lists everything with its description.

local M = MAIN_MOD

-- bind(keys, description, action, opts)
local function bind(keys, desc, action, opts)
    opts = opts or {}
    opts.description = desc
    hl.bind(keys, action, opts)
end

local function exec(cmd) return hl.dsp.exec_cmd(cmd) end
local function app(cmd) return hl.dsp.exec_cmd(APP .. cmd) end
local function noctalia(cmd) return hl.dsp.exec_cmd(NOCTALIA .. cmd) end

-- Hardware keys should work on the lock screen and repeat while held.
local HW        = { locked = true, repeating = true }
local HW_ONCE   = { locked = true }

-- Number-row keycodes, so binds survive a keyboard layout switch. 1..9 => 10..18, 0 => 19.
local function digit(n) return "code:" .. (n == 10 and 19 or 9 + n) end

----------------------------------------------------------------------
-- Lua replacements for the old window-pop and window-close-all scripts
----------------------------------------------------------------------

-- Toggle the focused window between tiled and a centred, pinned float.
local function windowPop(width, height)
    local w = hl.get_active_window()
    if not w then return end
    if w.pinned then
        hl.dispatch(hl.dsp.window.pin({ action = "disable", window = w }))
        hl.dispatch(hl.dsp.window.float({ action = "disable", window = w }))
        hl.dispatch(hl.dsp.window.tag({ tag = "-pop", window = w }))
    else
        hl.dispatch(hl.dsp.window.float({ action = "enable", window = w }))
        hl.dispatch(hl.dsp.window.resize({ x = width or 1300, y = height or 900, window = w }))
        hl.dispatch(hl.dsp.window.center({ window = w }))
        hl.dispatch(hl.dsp.window.pin({ action = "enable", window = w }))
        hl.dispatch(hl.dsp.window.alter_zorder({ mode = "top", window = w }))
        hl.dispatch(hl.dsp.window.tag({ tag = "+pop", window = w }))
    end
end

-- Close every window and go back to workspace 1.
local function closeAllWindows()
    for _, w in ipairs(hl.get_windows()) do
        hl.dispatch(hl.dsp.window.close({ window = w }))
    end
    hl.dispatch(hl.dsp.focus({ workspace = "1" }))
end

-- Cursor zoom. No upper limit before; capped at 5x now so it can't run away.
local function zoom(delta)
    if delta == nil then
        hl.config({ cursor = { zoom_factor = 1.0 } })
        return
    end
    local z = hl.get_config("cursor:zoom_factor") + delta
    hl.config({ cursor = { zoom_factor = math.max(1.0, math.min(5.0, z)) } })
end

----------------------------------------------------------------------
-- Applications
----------------------------------------------------------------------

bind(M .. " + Return",               "Terminal",               exec(TERMINAL .. ' --dir="$(terminal-cwd)"'))
bind(M .. " + ALT + Return",         "Tmux",                   exec(TERMINAL .. ' --dir="$(terminal-cwd)" tmux new'))
bind(M .. " + SHIFT + Return",       "Browser",                exec(BROWSER))
bind(M .. " + SHIFT + B",            "Browser",                exec(BROWSER))
bind(M .. " + SHIFT + ALT + B",      "Browser (private)",      exec(BROWSER .. " --private"))
bind(M .. " + SHIFT + F",            "File manager",           app("nautilus --new-window"))
bind(M .. " + ALT + SHIFT + F",      "File manager (cwd)",     exec(APP .. 'nautilus --new-window "$(terminal-cwd)"'))
bind(M .. " + SHIFT + M",            "Music",                  exec("launch-or-focus spotify"))
bind(M .. " + SHIFT + ALT + M",      "Music TUI",              exec("launch-or-focus-tui cliamp"))
bind(M .. " + SHIFT + N",            "Editor",                 exec("launch-editor"))
bind(M .. " + SHIFT + T",            "Activity",               exec("launch-tui btop"))
bind(M .. " + SHIFT + D",            "Docker",                 exec("launch-tui lazydocker"))
bind(M .. " + SHIFT + O",            "Obsidian",               exec('launch-or-focus "^obsidian$" "' .. APP .. 'obsidian"'))
bind(M .. " + SHIFT + slash",        "Passwords",              app("1password"))
bind("XF86Calculator",               "Calculator",             app("gnome-calculator"))

----------------------------------------------------------------------
-- Noctalia (launcher, panels, notifications, session)
----------------------------------------------------------------------

bind(M .. " + Space",                "Launcher",               noctalia("panel-toggle launcher"))
bind(M .. " + CTRL + E",             "Emoji picker",           noctalia("panel-toggle launcher /emo"))
bind(M .. " + CTRL + V",             "Clipboard history",      noctalia("panel-toggle clipboard"))
bind(M .. " + Escape",               "Session menu",           noctalia("panel-toggle session"))
bind("XF86PowerOff",                 "Session menu",           noctalia("panel-toggle session"))
bind(M .. " + CTRL + L",             "Lock screen",            exec("lock-screen"))
bind(M .. " + Z",                    "Noctalia settings",      noctalia("settings-toggle"))
bind(M .. " + A",                    "Control center",         noctalia("panel-toggle control-center"))
bind(M .. " + SHIFT + W",            "Wallpaper picker",       noctalia("panel-toggle wallpaper"))

-- Notifications (was mako on SUPER + comma)
bind(M .. " + comma",                "Dismiss notification",   noctalia("notification-clear-active"))
bind(M .. " + ALT + comma",          "Act on notification",    noctalia("notification-invoke-latest"))
bind(M .. " + SHIFT + comma",        "Notification history",   noctalia("panel-toggle control-center notifications"))
bind(M .. " + SHIFT + ALT + comma",  "Do not disturb",         noctalia("notification-dnd-toggle"))

-- Toggles
bind(M .. " + CTRL + I",             "Keep awake",             noctalia("caffeine-toggle"))
bind(M .. " + CTRL + N",             "Night light",            noctalia("nightlight-force-toggle"))

-- Noctalia's window switcher: hold ALT and tap Tab, like macOS/Windows.
-- (Was a plain cyclenext. Swap to hl.dsp.window.cycle_next() if you prefer that.)
bind("ALT + Tab",                    "Window switcher",        noctalia("window-switcher hold"))
bind("ALT + SHIFT + Tab",            "Window switcher (back)", noctalia("window-switcher hold reverse"))

----------------------------------------------------------------------
-- Status and quick TUIs
----------------------------------------------------------------------

bind(M .. " + CTRL + ALT + T",       "Show time",              exec([[notify-send -u low "    $(date +"%A %H:%M  ·  %d %B %Y  ·  Week %V")"]]))
bind(M .. " + CTRL + ALT + B",       "Show battery",           exec([[notify-send -u low "$(battery-status)"]]))
bind(M .. " + CTRL + A",             "Audio controls",         exec("launch-or-focus-tui wiremix"))
bind(M .. " + CTRL + B",             "Bluetooth controls",     exec("rfkill unblock bluetooth && launch-or-focus-tui bluetui"))
bind(M .. " + CTRL + W",             "Wifi controls",          exec("rfkill unblock wifi && launch-or-focus-tui nmtui"))
bind(M .. " + CTRL + T",             "Activity",               exec("launch-or-focus-tui btop"))

----------------------------------------------------------------------
-- Capture
----------------------------------------------------------------------

bind("Print",                        "Screenshot (region)",    noctalia("screenshot-region"))
bind("SHIFT + Print",                "Screenshot (screen)",    noctalia("screenshot-fullscreen"))
bind("CTRL + Print",                 "Screenshot and annotate", noctalia("screenshot-annotate"))
bind("ALT + Print",                  "Screen recording",       exec("capture-screenrecording"))
bind("ALT + SHIFT + Print",          "Screen recording + audio", exec("capture-screenrecording --with-desktop-audio --with-microphone-audio"))
bind(M .. " + Print",                "Color picker",           exec("pkill hyprpicker || hyprpicker -a"))
bind(M .. " + CTRL + Print",         "Text from screen (OCR)", exec("capture-text"))

----------------------------------------------------------------------
-- Media, volume and brightness (OSD is drawn by Noctalia)
----------------------------------------------------------------------

bind("XF86AudioRaiseVolume",         "Volume up",              noctalia("volume-up"), HW)
bind("XF86AudioLowerVolume",         "Volume down",            noctalia("volume-down"), HW)
bind("ALT + XF86AudioRaiseVolume",   "Volume up 1%",           noctalia("volume-up 1"), HW)
bind("ALT + XF86AudioLowerVolume",   "Volume down 1%",         noctalia("volume-down 1"), HW)
bind("XF86AudioMute",                "Mute",                   noctalia("volume-mute"), HW_ONCE)
bind("XF86AudioMicMute",             "Mute microphone",        noctalia("mic-mute"), HW_ONCE)
bind(M .. " + XF86AudioMute",        "Switch audio output",    exec("audio-output-switch"), HW_ONCE)

bind("XF86MonBrightnessUp",          "Brightness up",          noctalia("brightness-up"), HW)
bind("XF86MonBrightnessDown",        "Brightness down",        noctalia("brightness-down"), HW)
bind("ALT + XF86MonBrightnessUp",    "Brightness up 1%",       noctalia("brightness-up 1%"), HW)
bind("ALT + XF86MonBrightnessDown",  "Brightness down 1%",     noctalia("brightness-down 1%"), HW)
bind("SHIFT + XF86MonBrightnessUp",  "Brightness maximum",     noctalia("brightness-set 100%"), HW_ONCE)
bind("SHIFT + XF86MonBrightnessDown","Brightness minimum",     noctalia("brightness-set 1%"), HW_ONCE)
bind("XF86KbdBrightnessUp",          "Keyboard light up",      noctalia("keyboard-backlight-up"), HW)
bind("XF86KbdBrightnessDown",        "Keyboard light down",    noctalia("keyboard-backlight-down"), HW)
bind("XF86KbdLightOnOff",            "Keyboard light on/off",  noctalia("keyboard-backlight-toggle"), HW_ONCE)

bind("XF86AudioPlay",                "Play/pause",             noctalia("media toggle"), HW_ONCE)
bind("XF86AudioPause",               "Play/pause",             noctalia("media toggle"), HW_ONCE)
bind("XF86AudioNext",                "Next track",             noctalia("media next"), HW_ONCE)
bind("XF86AudioPrev",                "Previous track",         noctalia("media previous"), HW_ONCE)

----------------------------------------------------------------------
-- Universal clipboard (SUPER + C/V/X works in terminals too)
----------------------------------------------------------------------

bind(M .. " + C", "Copy",  hl.dsp.send_shortcut({ mods = "CTRL",  key = "Insert" }))
bind(M .. " + V", "Paste", hl.dsp.send_shortcut({ mods = "SHIFT", key = "Insert" }))
bind(M .. " + X", "Cut",   hl.dsp.send_shortcut({ mods = "CTRL",  key = "X" }))

----------------------------------------------------------------------
-- Windows
----------------------------------------------------------------------

bind(M .. " + W",                    "Close window",           hl.dsp.window.close())
bind("CTRL + ALT + Delete",          "Close all windows",      closeAllWindows)
bind(M .. " + J",                    "Toggle split",           hl.dsp.layout("togglesplit"))
bind(M .. " + P",                    "Pseudo tile",            hl.dsp.window.pseudo())
bind(M .. " + T",                    "Toggle floating",        hl.dsp.window.float({ action = "toggle" }))
bind(M .. " + F",                    "Full width",             hl.dsp.window.fullscreen({ mode = "maximized" }))
bind(M .. " + ALT + F",              "Full screen",            hl.dsp.window.fullscreen({ mode = "fullscreen" }))
bind(M .. " + CTRL + F",             "Tiled full screen",      hl.dsp.window.fullscreen_state({ internal = 0, client = 2, action = "toggle" }))
bind(M .. " + O",                    "Pop out window",         function() windowPop() end)

for _, d in ipairs({ "left", "right", "up", "down" }) do
    local Key = d:sub(1, 1):upper() .. d:sub(2)
    bind(M .. " + " .. Key,               "Focus " .. d,             hl.dsp.focus({ direction = d }))
    bind(M .. " + SHIFT + " .. Key,       "Swap window " .. d,       hl.dsp.window.swap({ direction = d }))
    bind(M .. " + SHIFT + ALT + " .. Key, "Workspace to monitor " .. d, hl.dsp.workspace.move({ monitor = d:sub(1, 1) }))
    bind(M .. " + ALT + " .. Key,         "Into group " .. d,        hl.dsp.window.move({ into_group = d }))
end


-- Resize with SUPER + minus/equal (SHIFT for height)
bind(M .. " + code:20",              "Narrower",               hl.dsp.window.resize({ x = -100, y = 0, relative = true }), { repeating = true })
bind(M .. " + code:21",              "Wider",                  hl.dsp.window.resize({ x = 100,  y = 0, relative = true }), { repeating = true })
bind(M .. " + SHIFT + code:20",      "Shorter",                hl.dsp.window.resize({ x = 0, y = -100, relative = true }), { repeating = true })
bind(M .. " + SHIFT + code:21",      "Taller",                 hl.dsp.window.resize({ x = 0, y = 100,  relative = true }), { repeating = true })

-- Mouse: SUPER + left drag moves, right drag resizes
bind(M .. " + mouse:272",            "Move window",            hl.dsp.window.drag(),   { mouse = true })
bind(M .. " + mouse:273",            "Resize window",          hl.dsp.window.resize(), { mouse = true })

----------------------------------------------------------------------
-- Workspaces and monitors
----------------------------------------------------------------------

for i = 1, 10 do
    local key = digit(i)
    local ws  = tostring(i)
    bind(M .. " + " .. key,               "Workspace " .. ws,             hl.dsp.focus({ workspace = ws }))
    bind(M .. " + SHIFT + " .. key,       "Move to workspace " .. ws,     hl.dsp.window.move({ workspace = ws }))
    bind(M .. " + SHIFT + ALT + " .. key, "Send to workspace " .. ws,     hl.dsp.window.move({ workspace = ws, follow = false }))
end

bind(M .. " + Tab",                  "Next workspace",         hl.dsp.focus({ workspace = "e+1" }))
bind(M .. " + SHIFT + Tab",          "Previous workspace",     hl.dsp.focus({ workspace = "e-1" }))
bind(M .. " + CTRL + Tab",           "Last workspace",         hl.dsp.focus({ workspace = "previous" }))
bind(M .. " + mouse_down",           "Next workspace",         hl.dsp.focus({ workspace = "e+1" }))
bind(M .. " + mouse_up",             "Previous workspace",     hl.dsp.focus({ workspace = "e-1" }))
bind("CTRL + ALT + Tab",             "Next monitor",           hl.dsp.focus({ monitor = "+1" }))
bind("CTRL + ALT + SHIFT + Tab",     "Previous monitor",       hl.dsp.focus({ monitor = "-1" }))

bind(M .. " + S",                    "Scratchpad",             hl.dsp.workspace.toggle_special("scratchpad"))
bind(M .. " + ALT + S",              "Send to scratchpad",     hl.dsp.window.move({ workspace = "special:scratchpad", follow = false }))

----------------------------------------------------------------------
-- Groups
----------------------------------------------------------------------

bind(M .. " + G",                    "Toggle group",           hl.dsp.group.toggle())
bind(M .. " + ALT + G",              "Leave group",            hl.dsp.window.move({ out_of_group = true }))
bind(M .. " + ALT + Tab",            "Next in group",          hl.dsp.group.next())
bind(M .. " + ALT + SHIFT + Tab",    "Previous in group",      hl.dsp.group.prev())
bind(M .. " + CTRL + Left",          "Previous in group",      hl.dsp.group.prev())
bind(M .. " + CTRL + Right",         "Next in group",          hl.dsp.group.next())
bind(M .. " + ALT + mouse_down",     "Next in group",          hl.dsp.group.next())
bind(M .. " + ALT + mouse_up",       "Previous in group",      hl.dsp.group.prev())
for i = 1, 5 do
    bind(M .. " + ALT + " .. digit(i), "Group tab " .. i,      hl.dsp.group.active({ index = i }))
end

----------------------------------------------------------------------
-- Zoom
----------------------------------------------------------------------

bind(M .. " + CTRL + Z",             "Zoom in",                function() zoom(1) end)
bind(M .. " + CTRL + ALT + Z",       "Reset zoom",             function() zoom(nil) end)
