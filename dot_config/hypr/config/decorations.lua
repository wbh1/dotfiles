-- Look and feel: https://wiki.hypr.land/configuring/core/config-options/

hl.config({
    general = {
        gaps_in     = 8,
        gaps_out    = 16,
        border_size = 2,
        col = {
            active_border   = ACTIVE_BORDER,
            inactive_border = INACTIVE_BORDER,
        },
        resize_on_border = false,
        allow_tearing    = false,
        layout           = "dwindle",
    },

    decoration = {
        rounding = 8,
        shadow = {
            enabled        = true,
            range          = 16,
            render_power   = 4,
            color          = ACTIVE_SHADOW,
            color_inactive = INACTIVE_SHADOW,
        },
        blur = {
            enabled    = true,
            size       = 2,
            passes     = 2,
            special    = true,
            brightness = 0.60,
            contrast   = 0.75,
        },
    },

    group = {
        col = {
            border_active          = ACTIVE_BORDER,
            border_inactive        = INACTIVE_BORDER,
            border_locked_active   = ACTIVE_BORDER,
            border_locked_inactive = INACTIVE_BORDER,
        },
        groupbar = {
            font_size            = 12,
            font_family          = "monospace",
            font_weight_active   = "ultraheavy",
            font_weight_inactive = "normal",
            indicator_height     = 0,
            indicator_gap        = 5,
            height               = 22,
            gaps_in              = 5,
            gaps_out             = 0,
            text_color           = "rgb(ffffff)",
            text_color_inactive  = "rgba(ffffff90)",
            col = {
                active   = "rgba(00000040)",
                inactive = "rgba(00000020)",
            },
            gradients                 = true,
            gradient_rounding         = 0,
            gradient_round_only_edges = false,
        },
    },

    dwindle = {
        preserve_split = true,
        force_split    = 2,
    },
    master = {
        new_status = "master",
    },
    scrolling = {
        column_width = 0.49,
    },
    -- Avoid overly wide single-window layouts on wide screens:
    -- layout = { single_window_aspect_ratio = "1 1" },
})
