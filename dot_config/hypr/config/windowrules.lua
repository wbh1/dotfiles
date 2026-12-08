-- Window and layer rules: https://wiki.hypr.land/configuring/core/rules/
-- Rules apply in order: every window is tagged default-opacity first, app rules
-- may remove the tag, and the opacity rule at the end applies to what is left.

local function rule(match, effects)
    effects.match = match
    hl.window_rule(effects)
end

rule({ class = ".*" }, { name = "suppress-maximize-events", suppress_event = "maximize" })
rule({ class = ".*" }, { tag = "+default-opacity" })

-- Fix some dragging issues with XWayland
rule({ class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
     { name = "fix-xwayland-drags", no_focus = true })

---- Noctalia ----
rule({ class = [[^(dev\.)?(noctalia\.Noctalia(\.Settings)?)$]] },
     { float = true, size = { "monitor_w*0.70", "monitor_h*0.70" } })

-- Noctalia animates its own surfaces; Hyprland's layer animations on top of
-- them glitch. Blur stays on. From docs.noctalia.dev compositor settings.
hl.layer_rule({
    name  = "noctalia",
    match = { namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$" },
    no_anim      = true,
    ignore_alpha = 0.5,
    blur         = true,
    blur_popups  = true,
})

---- Password manager ----
rule({ class = "^(1[p|P]assword)$" }, { no_screen_share = true, tag = "+floating-window" })

---- Browsers ----
local chromium = [[((google-)?[cC]hrom(e|ium)|[bB]rave-browser|[mM]icrosoft-edge|Vivaldi-stable|helium)]]
local firefox  = [[([fF]irefox|zen|librewolf)]]
local videoApps = [[(chrome-youtube.com__-Default|chrome-app.zoom.us__wc_home-Default)]]

rule({ class = chromium }, { tag = "+chromium-based-browser" })
rule({ class = firefox },  { tag = "+firefox-based-browser" })
rule({ tag = "chromium-based-browser" }, { tag = "-default-opacity" })
rule({ tag = "firefox-based-browser" },  { tag = "-default-opacity" })

-- Video apps: drop the browser tag so they get no opacity
rule({ class = videoApps }, { tag = "-chromium-based-browser" })
rule({ class = videoApps }, { tag = "-default-opacity" })

-- Force chromium-based browsers into a tile to deal with the --app bug
rule({ tag = "chromium-based-browser" }, { tile = true })

-- Only a subtle opacity change, but not for video sites
rule({ tag = "chromium-based-browser" }, { opacity = "1.0 0.985" })
rule({ tag = "firefox-based-browser" },  { opacity = "1.0 0.985" })

-- Hide the screen-sharing notification bar (its Hide button is broken on Wayland)
rule({ title = ".*is sharing.*" }, { workspace = "special silent" })

---- Picture-in-picture ----
rule({ title = "(Picture.?in.?[Pp]icture)" }, { tag = "+pip" })
rule({ tag = "pip" }, {
    tag               = "-default-opacity",
    float             = true,
    pin               = true,
    size              = { "600", "338" },
    keep_aspect_ratio = true,
    border_size       = 0,
    opacity           = "1 1",
    move              = { "monitor_w-window_w-40", "monitor_h*0.04" },
})

---- Floating windows ----
rule({ tag = "floating-window" }, { float = true, center = true, size = { "875", "600" } })

rule({ class = [[(tui\.(bluetui|nmtui|wiremix|btop)|org.codeberg.dnkl.foot|org.gnome.NautilusPreviewer|org.gnome.Evince|com.gabm.satty|TUI.float|imv|mpv)]] },
     { tag = "+floating-window" })
rule({
    class = [[(xdg-desktop-portal-gtk|sublime_text|DesktopEditors|org.gnome.Nautilus)]],
    title = [[^(Open.*Files?|Open [F|f]older.*|Save.*Files?|Save.*As|Save|All Files|.*wants to [open|save].*|[C|c]hoose.*)]],
}, { tag = "+floating-window" })
rule({ class = "org.gnome.Calculator" }, { float = true })

-- No transparency on media windows
local media = [[^(zoom|vlc|mpv|org.kde.kdenlive|com.obsproject.Studio|com.github.PintaProject.Pinta|imv|org.gnome.NautilusPreviewer)$]]
rule({ class = media }, { tag = "-default-opacity", opacity = "1 1" })

-- Popped windows (window-pop in binds.lua) and idle inhibition by tag
rule({ tag = "pop" },    { rounding = 8 })
rule({ tag = "noidle" }, { idle_inhibit = "always" })

---- Terminals ----
rule({ class = "(Alacritty|kitty|com.mitchellh.ghostty|foot)" }, { tag = "+terminal" })
rule({ tag = "terminal" }, { tag = "-default-opacity", opacity = "0.985 0.96" })

-- Scroll nicely in the terminal
rule({ class = "(Alacritty|kitty)" },      { scroll_touchpad = 1.5 })
rule({ class = "com.mitchellh.ghostty" }, { scroll_touchpad = 0.2 })

---- Other apps ----
rule({ class = "^Typora$", title = "^Print$" }, { float = true, center = true })
rule({ class = "(Share|localsend)" }, { float = true, center = true })
rule({ class = "localsend" }, { size = { "1100", "700" } })

-- Apply default opacity after apps have had a chance to opt out
rule({ tag = "default-opacity" }, { opacity = "0.985 0.96" })
