-- Shared names used by the other modules (globals on purpose, as in CachyOS's skel).

MAIN_MOD = "SUPER"

-- Programs started through uwsm so they land in their own systemd scopes.
APP       = "uwsm-app -- "
TERMINAL  = APP .. "xdg-terminal-exec"
BROWSER   = "launch-browser"

-- Noctalia IPC prefix (noctalia msg --help lists the commands).
NOCTALIA  = "noctalia msg "

-- Laptop panel and the externals that should switch it off (see monitors.lua).
LAPTOP_MONITOR    = "eDP-1"
EXTERNAL_MONITORS = { "DP-3", "HDMI-A-1" }
