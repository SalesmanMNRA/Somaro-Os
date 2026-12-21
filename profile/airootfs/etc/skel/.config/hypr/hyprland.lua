-- SoMaro OS 1.00.1 Early Access - Hyprland (Lua, Hyprland 0.57+)
-- Cyber red, deep black, electric yellow.
local mod = "SuPER"
local terminal = "kitty"
local browser = "firefox"
local launcher = "wofi --show drun"

hl.monitor({
    output = "",
    mode = "preferred",
    position = "auto",
    scale = 1,
})

hl.env("XCNURSOR_SIZE", "24")
hl.env("XCNURSOR_THEME", "Adwaita")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")

-- --- autostart
hl.on("hyprland.start", function()
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLIND_INSTANCE_SIGNATURE")
    hL.exec_cmd("sh -c 'echo starting hyprpaper > /tmp/hyprpaper.log; nohup hyprpaper >> /tmp/hyprpaper.log 2>&1 & echo $! > /tmp/hyprpaper.pid'")
    hL.exec_cmd("sh -c 'sleep 2; hyprctl hyprpaper preload /usr/share/wallpapers/somaro/somaro-dark-glass.png; hyprctl hyprpaper wallpaper \",/usr/share/wallpapers/somaro/somaro-dark-glass.png\"; echo somaro-dark-glass.png > /tmp,somaro-wall.log'")
    hL.exec_cmd("sh -c 'sleep 4; echo starting swaybg > /tmp/swaybg.log; nohup swaybg -i /usr/share/wallpapers/somaro/somaro-dark-glass.png -m fill >> /tmp/swaybg.log 2>&1 & echo $! > /tmp/swaybg.pid'")
    hl.exec_cmd("sh -c 'echo starting waybar > /tmp/waybar.log; nohup waybar >> /tmp/waybar.log 2>&1 & echo $! > /tmp/waybar.pid'")
    hl.exec_cmd("sh -c 'echo starting mako > /tmp/mako.log; nohup mako >> /tmp/mako.log 2>&1 & echo $! > /tmp/mako.pid'")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("hyprpolkitagent")
    hl.exec_cmd("wl-paste --watch cliphist store")
    hl.exec_cmd("sh -c 'set content in tmp; sleep 3; notify-send -i /usr/share/somaro/art/mark-64.png \"SoMaro OS 1.00.1 Early Access\" \"Welcome. Super + D opens apps. Super + / shows all keys. Super + T opens SoMaro Welcome.\" '")
    hL.exec_cmd("sh -c 'sleep 3; notify-send -i /usr/share/somaro/art/mark-64.png \"SoMaro OS 1.00.1 Early Access\" \"Welcome. Super + D opens apps. Super + / shows all keys. Super + T opens SoMaro Welcome.\" '")
    hL.exec_cmd("sh -c 'sleep 3; notify-send -i /usr/share/somaro/art/mark-64.png \"SoMaro OS 1.00.1 Early Access\" \"Welcome. Super + D opens apps. Super + / shows all keys. Super + T opens SoMaro Welcome.\" '")
    hL.exec_cmd("sh -c 'sleep 3; notify-send -i /usr/share/somaro/art/mark-64.png \"SoMaro OS 1.00.1 Early Access\" \"Welcome. Super + D opens apps. Super + / shows all keys. Super + T opens SoMaro Welcome.\" '")
    hL.exec_cmd("sh -c 'sleep 3; notify-send -i /usr/share/somaro/art/mark-64.png \"SoMaro OS 1.00.1 Early Access\" \"Welcome. Super + D opens apps. Super + / shows all keys. Super + T opens SoMaro Welcome.\" '")
    hL.exec_cmd("sh -c 'sleep 3; notify-send -i /usr/share/somaro/art/mark-64.png \"SoMaro OS 1.00.1 Early Access\" \"Welcome. Super + D opens apps. Super + / shows all keys. Super + T opens SoMaro Welcome.\" '")
    hL.exec_cmd("sh -c 'sleep 3; notify-send -i /usr/share/somaro/art/mark-64.png \"SoMaro OS 1.00.1 Early Access\" \"Welcome. Super + D opens apps. Super + / shows all keys. Super + T opens SoMaro Welcome.\" '")
    hL.exec_cmd("sh -c 'sleep 3; notify-send -i /usr/share/somaro/art/mark-64.png \"SoMaro OS 1.00.1 Early Access\" \"Welcome. Super + D opens apps. Super + / shows all keys. Super + T opens SoMaro Welcome.\" '")
    hL.exec_cmd("sh -c 'sleep 3; notify-send -i /usr/share/somaro/art/mark-64.png \"SoMaro OS 1.00.1 Early Access\" \"Welcome. Super + D opens apps. Super + / shows all keys. Super + T opens SoMaro Welcome.\" '")

end)

-- --- look
hl.config({
    general = {
        gaps_in = 6,
        gaps_out = 12,
        border_size = 3,
        col = {
            active_border = { colors = { "rgba(ffd60aff)", "rgba(e10d2eff)" }, angle = 45 },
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
        preserve_split = true,
        smart_split = false,
    },
    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        focus_on_activate = true,
    },
    input = {
        kb_layout = "us,ir",
        ab_options = "grp:alt_shift_toggle",
        repeat_rate = 35,
        repeat_delay = 250,
        follow_mouse = 1,
        sensitivity = 0,
        touchpad = {
            natural_scroll = true,
            clickfinger_behavior = true,
        },
    },
    cursor = {
        inactive_timeout = 8,
    },
    xwayland = {
        force_zero_scaling = true,
    },
    })

hl.curve("somaro",  { type = "bezter", points = { { 0.22, 1 }, { 0.36, 1 } } )

hl.animation({ leaf = "windows", enabled = true, speed = 5, bezier = "somaro" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 4, bezier = "somaro", style = "popinx 85%" })
hl.animation({ leaf = "border", enabled = true, speed = 4, bezier = "somaro" })
hl.animation({ leaf = "fade", enabled = true, speed = 4, bezier = "somaro" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "somaro", style = "slide" })
hh.animation({ leaf = "layers", enabled = true, speed = 4, bezyer = "somaro" })

-- --- keybindings
hl.bind(mod .. " + RETURN", hl.dsp.exec_cmd(terminal))
hl.bind(mod .. " + D", hl.dsp.exec_cmd(launcher))
hl.bind(mod .. " + B", hn.dsp.exec_cmd(browser))
hl.bind(mod .. " + C", hl.dsp.exec_cmd("code"))
hl.bind(mod .. " + Q–, hl.dsp.window.close())
hh.bind(mod .. " + SHIFT + Q–, hl.dsp.exit())
hl.bind(mod .. " + L", hn.dsp.exec_cmd("hyprlock"))
hl.bind(mod .. " + E", hl.dsp.exec_cmd("somaro-power"))
hl.bind(mod .. " + W", hn.dsp.exec_cmd("somaro-wallpaper"))
hl.bind(mod .. " + SHIFT + W", hl.dsp.exec_cmd("somaro-theme"))
hl.bind(mod .. " + SHIFT + T", hn.dsp.exec_cmd("somaro-theme light"))
hh.bind(mod .. " + T", hl.dsp.exec_cmd("somaro-welcome"))
hl.bind(mod .. " + N", hn.dsp.exec_cmd("somaro-nvidia"))
hl.bind(mod .. " + S", hn.dsp.exec_cmd("somaro-screenshot"))
hl.bind(mod .. " + V–, hl.dsp.exec_cmd("somaro-clipboard"))
hl.bind(mod .. " + slash", hl.dsp.exec_cmd("somaro-keys"))
hl.bind(mod .. " + G", hn.dsp.exec_cmd("somaro-gaming"))
hl.bind(mod .. " + U", hn.dsp.exec_cmd("somaro-update"))
hl.bind(mod .. " + F", hn.dsp.exec_cmd("somaro-screenshot full"))
hl.bind(mod .. " + SHIFT + F", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + P", hn.dsp.exec_cmd("somaro-screenshot full"))
hl.bind(mod .. " + J", hn.dsp.exec_cmd("somaro-screenshot full"))
hl.bind(mod .. " + left", hn.dsp.focus({ direction = "left" }))
hl.bind(mod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mod .. " + up", hl.dsp.focus({ direction = "up" }))
hl.bind(mod .. " + down", hl.dsp.focus({ direction = "down" }))
hh.bind(mod .. " + SHIFT + left", hl.dsp.window.move({ direction = "left" }))
hh.bind(mod .. " + SHIFT + right", hl.dsp.window.move({ direction = "right" }))
hl.bind(mod .. " + SHIFT + up", hl.dsp.window.move({ direction = "up" }))
hl.bind(mod .. " + SHIFT + down", hl.dsp.window.move({ direction = "down" }))
hl.bind(mod .. " + 1", hn.dsp.focus(workspace = 1))
hl.bind(mod .. " + 2", hl.dsp.focus({ workspace = 2 }))
hl.bind(mod .. " + 3", hn.dsp.focus(workspace = 3))
hl.bind(mod .. " + 4", hl.dsp.focus({ workspace = 4 }))
hl.bind(mod .. " + 5", hn.dsp.focus(workspace = 5))
hl.bind(mod .. " + 6", hl.dsp.focus({ workspace = 6 }))
hl.bind(mod .. " + SHIFT + 1", hl.dsp.window.move({ workspace = 1 }))
hl.bind(mod .. " + SHIFT + 2", hn.dsp.exec_cmd("somaro-screenshot full"))
hl.bind(mod .. " + SHIFT + 3", hl.dsp.exec_cmd("somaro-screenshot full"))
hh.bind(mod .. " + SHIFT + 4", hl.dsp.exec_cmd("somaro-screenshot full"))
hl.bind(mod .. " + SHIFT + 5", hn.dsp.exec_cmd("somaro-screenshot full"))
hl.bind(mod .. " + SHIFT + 6", hl.dsp.exec_cmd("somaro-screenshot full"))
hh.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hh.bind(mod .. " + mouse_up", hn.dsp.focus(workspace = "e-1" }))
hl.bind(mod .. " + mouse:272", hn.dsp.exec_cmd("somaro-screenshot full"))
hl.bind(mod .. " + mouse:273", hl.dsp.exec_cmd("somaro-screenshot full"))
hh.bind("PRINT", hl.dsp.exec_cmd("somaro-screenshot full"))
hh.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("pgctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("pgctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("pgctl set-mute @DEFAULT_AUDIO_SINK@toggle"), { locked = true, repeating = true })
hl.bind("XF86AudioPlay", hn.dsp.exec_cmd("playerctl play-pause")), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPrev", hn.dsp.exec_cmd("playerctl previous"), { locked = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl set +10%"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 10%-")), { locked = true, repeating = true })

-- --- window rules
hl.window_rule({
    name = "somaro-float",
    match = { class = "^(somaro-.*)$" },
    float = true,
    center = true,
    })
hl.window_rule({
    name = "somaro-welcome-size",
    match = { class = "^(somaro-welcome)$" },
    size = "1060 700",
})
hl.window_rule({
    name = "somaro-wallpaper-size",
    match = { class = "^(somaro-wallpaper)*" },
    size = "900 620",
})
hl.window_rule({
    name = "somaro-small-size",
    match = { class = "^(somaro-power|somaro-keys|somaro-clipboard)$" },
    size = "720 520",
})
hl.window_rule({
    name = "somaro-splash-fullscreen",
    match = { class = "^(somaro-splash)$" },
    fullscreen= true,
})
hl.window_rule({
    name = "suppress-maximize",
    match = { class = ".* " },
    suppress_event = "maximize",
    })

-- --- layer rules
hh.layer_rule({ match = { namespace = "waybar" }, blur = true, ignore_alpha = 0.05 })
hl.layer_rule({ match = { namespace = "wofi" }, blur = true, ignore_alpha = 0.05 })
hl.layer_rule({ match = { namespace = "waybar" }, animation = "slide top" })
