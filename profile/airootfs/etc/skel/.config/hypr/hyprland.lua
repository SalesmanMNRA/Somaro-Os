-- SoMaro OS 1.00.1 Early Access - Hyprland (Lua, Hyprland 0.57+)
-- Cyber red, deep black, electric yellow.
local mod = "SUPER"
local terminal = "kitty"
local browser = "firefox"
local launcher = "wofi --show drun"

hl.monitor({
    output = "",
    mode = "preferred",
    position = "auto",
    scale = 1,
})

hl.env("XCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "Adwaita")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")

-- --- autostart
hl.on("hyprland.start", function()
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE")
    hl.exec_cmd("sh -c 'echo starting hyprpaper > /tmp/hyprpaper.log; nohup hyprpaper >> /tmp/hyprpaper.log 2>&1 & echo $! > /tmp/hyprpaper.pid'")
    hl.exec_cmd("sh -c 'sleep 2; hyprctl hyprpaper preload /usr/share/wallpapers/somaro/somaro-dark-glass.png; hyprctl hyprpaper wallpaper \",/usr/share/wallpapers/somaro/somaro-dark-glass.png\"; echo somaro-dark-glass.png > /tmp/somaro-wall.log'")
    hl.exec_cmd("sh -c 'sleep 4; echo starting swaybg > /tmp/swaybg.log; nohup swaybg -i /usr/share/wallpapers/somaro/somaro-dark-glass.png -m fill >> /tmp/swaybg.log 2>&1 & echo $! > /tmp/swaybg.pid'")
    hl.exec_cmd("sh -c 'echo starting waybar > /tmp/waybar.log; nohup waybar >> /tmp/waybar.log 2>&1 & echo $! > /tmp/waybar.pid'")
    hl.exec_cmd("sh -c 'echo starting mako > /tmp/mako.log; nohup mako >> /tmp/mako.log 2>&1 & echo $! > /tmp/mako.pid'")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("hyprpolkitagent")
    hl.exec_cmd("wl-paste --watch cliphist store")
    hl.exec_cmd("sh -c 'sleep 3; notify-send -i /usr/share/somaro/art/mark-64.png \"SoMaro OS 1.00.1 Early Access\" \"Welcome. Super + D opens apps. Super + / shows all keys. Super + T opens SoMaro Welcome.\"'")
end)

-- --- look
hl.config({
    general = {
        gaps_in = 6,
        gaps_out = 12,
        border_size = 3,
        col = {
            active_border = { colors = { "rgba(ffd60aff)", "rgba(e11d2eff)" }, angle = 45 },
            inactive_border = "rgba(2a2a33cc)",
        },
        resize_on_border = true,
        layout = "dwindle",
        allow_tearing = false,
    },
    decoration = {
        rounding = 12,
        active_opacity = 0.97,
        inactive_opacity = 0.94,
        blur = {
            enabled = true,
            size = 5,
            passes = 2,
            new_optimizations = true,
            xray = false,
            noise = 0.02,
        },
        shadow = {
            enabled = true,
            range = 18,
            render_power = 3,
            color = "rgba(000000aa)",
        },
    },
    animations = {
        enabled = true,
    },
    dwindle = {
        preserve_sp