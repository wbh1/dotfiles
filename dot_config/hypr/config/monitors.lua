-- Monitors: https://wiki.hypr.land/configuring/core/monitors/
-- List outputs with: hyprctl monitors

hl.monitor({ output = "DP-3", mode = "2560x1440@60", position = "auto", scale = "1.25" })
hl.monitor({ output = "",     mode = "preferred",    position = "auto", scale = "auto" })

-- Turn the laptop panel off while an external monitor is connected, and back on
-- when it is unplugged. Replaces scripts/monitor-watcher.sh + monitor-switch.sh
-- (socat on the event socket and `hyprctl keyword`, which Hyprland 0.57 removed).
local function externalConnected()
    for _, monitor in ipairs(hl.get_monitors()) do
        for _, name in ipairs(EXTERNAL_MONITORS) do
            if monitor.name == name then
                return true
            end
        end
    end
    return false
end

local function applyLaptopRule()
    hl.monitor({
        output   = LAPTOP_MONITOR,
        mode     = "preferred",
        position = "auto",
        scale    = "1.33",
        disabled = externalConnected(),
    })
end

applyLaptopRule()
hl.on("monitor.added",   applyLaptopRule)
hl.on("monitor.removed", applyLaptopRule)
