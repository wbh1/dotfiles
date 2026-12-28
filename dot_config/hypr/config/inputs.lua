-- Input: https://wiki.hypr.land/configuring/core/config-options/#input

hl.config({
    input = {
        kb_layout  = "us",
        -- Right Alt is Compose, Caps Lock is Escape
        kb_options = "compose:ralt,caps:escape",

        repeat_rate  = 40,
        repeat_delay = 600,

        numlock_by_default = true,
        follow_mouse       = 1,
        sensitivity        = 0,

        touchpad = {
            natural_scroll       = true,
            clickfinger_behavior = true, -- two-finger click is right-click
            scroll_factor        = 0.4,
        },
    },
    misc = {
        key_press_enables_dpms  = true,
        mouse_move_enables_dpms = true,
    },
})

-- Touchpad gestures, off as before:
-- hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
