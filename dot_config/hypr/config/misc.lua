-- Miscellaneous behavior: https://wiki.hypr.land/configuring/core/config-options/#misc

hl.config({
    misc = {
        disable_hyprland_logo      = true,
        disable_splash_rendering   = true,
        disable_scale_notification = true,
        focus_on_activate          = true,
        anr_missed_pings           = 3,
        on_focus_under_fullscreen  = 1,
    },
    cursor = {
        hide_on_key_press         = true,
        warp_on_change_workspace  = 1,
    },
    binds = {
        -- Leaving a workspace from the scratchpad hides the scratchpad
        hide_special_on_workspace_change = true,
    },
    xwayland = {
        force_zero_scaling = true,
    },
    ecosystem = {
        no_update_news   = true,
        no_donation_nag  = true,
    },
})
