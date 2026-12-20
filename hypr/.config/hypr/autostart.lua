-- See https://wiki.hypr.land/Configuring/Basics/Autostart/

hl.on("hyprland.start", function ()
    -- Wallpaper: re-applies the last pick made with mainMod + W (see scripts/wallpaper.sh)
    hl.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/wallpaper.sh restore")
    -- Theme: re-makes the links to the last pick made with mainMod + SHIFT + T
    -- (see scripts/theme.sh), before the bar and notifications read their colors.
    hl.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/theme.sh restore; waybar & mako")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")

    -- Clipboard history (read back with mainMod + SHIFT + V)
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
end)
