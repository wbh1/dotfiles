-- Autostart. Noctalia replaces mako, waybar, swaybg, walker/elephant,
-- swayosd, hypridle and polkit-gnome (polkit_agent = true in its config).

hl.on("hyprland.start", function()
    -- Slow app launch fix: hand the session environment to systemd and D-Bus
    hl.exec_cmd("dbus-update-activation-environment --systemd --all")

    hl.exec_cmd("noctalia")
    hl.exec_cmd(APP .. "fcitx5 --disable notificationitem")
    hl.exec_cmd("power-profile-init")
end)
