-- Hyprland config (Lua, Hyprland >= 0.57)
-- Translated from the old hyprland.conf (kept alongside for reference).
-- Wiki: https://wiki.hypr.land/configuring/

------------------
---- MONITORS ----
------------------
-- Matched by model, not port, so swapping cables doesn't break the layout.
-- Left: ASUS VG27V 1080p — on HDMI it goes black at 165Hz, 144Hz works (165 needs DP).
-- Right: Dell AW3423DWF ultrawide (165Hz on DP, 100Hz max on HDMI).
hl.monitor({ output = "desc:ASUSTek COMPUTER INC ASUS VG27V", mode = "1920x1080@144", position = "0x0",    scale = 1 })
hl.monitor({ output = "desc:Dell Inc. AW3423DWF",             mode = "3440x1440@165", position = "1920x0", scale = 1 })
-- Anything else plugged in: sensible default to the right
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

---------------------
---- MY PROGRAMS ----
---------------------
local terminal    = "kitty"
local fileManager = "nautilus"
local menu        = "wofi --show drun"

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
hl.env("SUDO_ASKPASS", "/home/ahsan/.local/bin/askpass")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "phinger-cursors-dark")
hl.env("HYPRCURSOR_THEME", "phinger-cursors-dark")
hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("GBM_BACKEND", "nvidia-drm")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("NIXOS_OZONE_WL", "1")

-------------------
---- AUTOSTART ----
-------------------
-- Once at login (old exec-once)
hl.on("hyprland.start", function()
    hl.exec_cmd("waybar & swaync & hypridle & hyprpaper & streamdeck -n &")
    hl.exec_cmd("HANDY_NO_GTK_LAYER_SHELL=1 handy --start-hidden")
    hl.exec_cmd(terminal .. " -e sh -c 'tmux attach || tmux'")
end)

-- Every config load (old exec): dark theme for GTK4 / GTK3 apps
hl.exec_cmd('gsettings set org.gnome.desktop.interface color-scheme "prefer-dark"')
hl.exec_cmd('gsettings set org.gnome.desktop.interface gtk-theme "adw-gtk3"')

-----------------------
---- LOOK AND FEEL ----
-----------------------
local theme_ok, theme = pcall(dofile, os.getenv("HOME") .. "/.config/hypr/theme.lua")
if not theme_ok or type(theme) ~= "table" then
    theme = {
        active_border   = { colors = { "rgba(cba6f7ee)", "rgba(89b4faee)" }, angle = 45 },
        inactive_border = "rgba(45475aaa)",
    }
end

hl.config({
    cursor = {
        no_hardware_cursors = false,
    },
    general = {
        gaps_in     = 20,
        gaps_out    = 20,
        border_size = 2,
        col = {
            active_border   = theme.active_border,
            inactive_border = theme.inactive_border,
        },
        resize_on_border = false,
        allow_tearing    = false,
        layout           = "dwindle",
    },
    decoration = {
        rounding       = 10,
        rounding_power = 2,
        active_opacity   = 1.0,
        inactive_opacity = 1.0,
        shadow = {
            enabled      = true,
            range        = 4,
            render_power = 3,
            color        = 0xee1a1a1a,
        },
        blur = {
            enabled  = true,
            size     = 3,
            passes   = 1,
            vibrancy = 0.1696,
        },
    },
    animations = {
        enabled = true,
    },
    dwindle = {
        preserve_split = true,
    },
    master = {
        new_status = "master",
    },
    misc = {
        force_default_wallpaper = -1,
        disable_hyprland_logo   = false,
        vrr                     = 2,
    },
    xwayland = {
        force_zero_scaling = true,
    },
})

hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1} } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1} } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}    } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1} } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}  } })

hl.animation({ leaf = "global",        enabled = true, speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true, speed = 4.79, bezier = "easeOutQuint" })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 4.1,  bezier = "easeOutQuint", style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 1.49, bezier = "linear",       style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn",  enabled = true, speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })

---------------
---- INPUT ----
---------------
hl.config({
    input = {
        kb_layout  = "us",
        kb_variant = "",
        kb_model   = "",
        kb_options = "",
        kb_rules   = "",
        repeat_delay = 250,
        repeat_rate  = 50,
        follow_mouse = 1,
        sensitivity  = 0,
        touchpad = {
            natural_scroll = false,
        },
    },
})

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

hl.device({ name = "epic-mouse-v1", sensitivity = -0.5 })

---------------------
---- KEYBINDINGS ----
---------------------
local mainMod = "SUPER"
local function key(k) return mainMod .. " + " .. k end
local function exec(cmd) return hl.dsp.exec_cmd(cmd) end

hl.bind(key("return"),        exec(terminal))
hl.bind(key("C"),             hl.dsp.window.close())
hl.bind(key("SHIFT + Q"),     hl.dsp.exit())
hl.bind(key("E"),             exec(fileManager))
hl.bind(key("V"),             hl.dsp.window.float({ action = "toggle" }))
hl.bind(key("SHIFT + V"),     exec("cliphist list | wofi --dmenu | cliphist decode | wl-copy"))
hl.bind(key("space"),         exec(menu))
hl.bind(key("P"),             hl.dsp.window.pseudo())
hl.bind(key("J"),             hl.dsp.layout("togglesplit"))

-- Screenshots (click notification to annotate in Satty)
hl.bind("PRINT",              exec("hyprshot -s -m window -- /home/ahsan/.config/hypr/scripts/screenshot-notify.sh"))
hl.bind("SHIFT + PRINT",      exec("hyprshot -s -m region -- /home/ahsan/.config/hypr/scripts/screenshot-notify.sh"))

-- Lock screen
hl.bind(key("Escape"),        exec("pidof hyprlock || hyprlock"))

-- Tutorial & annotation shortcuts (Wayscriber)
hl.bind(key("F9"),            exec("/usr/bin/wayscriber --daemon-toggle"))
hl.bind(key("SHIFT + F9"),    exec("/usr/bin/wayscriber --light-toggle"))
hl.bind(key("CTRL + F9"),     exec("/usr/bin/wayscriber --daemon-toggle --freeze"))
hl.bind(key("F10"),           exec("killall showmethekey-gtk || showmethekey-gtk"))
-- termdown floating stopwatch: T = fresh, SHIFT+T = resume. Either hides it while up.
hl.bind(key("T"),             exec("/home/ahsan/.local/bin/termdown-float"))
hl.bind(key("SHIFT + T"),     exec("/home/ahsan/.local/bin/termdown-float --resume"))

-- Handy speech-to-text toggle
hl.bind(key("O"),             exec("handy --toggle-transcription"))

-- Slipring: X = vanish/appear, SHIFT+X = new room photo, M = mute/unmute voice
hl.bind(key("X"),             exec("/home/ahsan/projects/slipring/.venv/bin/slipring toggle"))
hl.bind(key("SHIFT + X"),     exec("/home/ahsan/projects/slipring/.venv/bin/slipring retake"))
hl.bind(key("M"),             exec("/home/ahsan/projects/slipring/.venv/bin/slipring mute"))

-- Focus (vim keys; j/k kept as in old config: j = up, k = down)
hl.bind(key("h"), hl.dsp.focus({ direction = "left" }))
hl.bind(key("l"), hl.dsp.focus({ direction = "right" }))
hl.bind(key("j"), hl.dsp.focus({ direction = "up" }))
hl.bind(key("k"), hl.dsp.focus({ direction = "down" }))

-- Workspaces 1-10
for i = 1, 10 do
    local k = tostring(i % 10)
    hl.bind(key(k),             hl.dsp.focus({ workspace = i }))
    hl.bind(key("SHIFT + " .. k), hl.dsp.window.move({ workspace = i }))
end

-- Scratchpad
hl.bind(key("S"),             hl.dsp.workspace.toggle_special("magic"))
hl.bind(key("SHIFT + S"),     hl.dsp.window.move({ workspace = "special:magic" }))

-- Scroll through workspaces
hl.bind(key("mouse_down"),    hl.dsp.focus({ workspace = "e+1" }))
hl.bind(key("mouse_up"),      hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize with mouse
hl.bind(key("mouse:272"),     hl.dsp.window.drag(),   { mouse = true })
hl.bind(key("mouse:273"),     hl.dsp.window.resize(), { mouse = true })

-- Media keys
hl.bind("XF86AudioRaiseVolume",  exec("wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",  exec("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",         exec("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",      exec("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",   exec("brightnessctl s 10%+"),                           { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", exec("brightnessctl s 10%-"),                           { locked = true, repeating = true })
hl.bind("XF86AudioNext",  exec("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", exec("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  exec("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  exec("playerctl previous"),   { locked = true })

-- Fullscreen
hl.bind(key("F"),             hl.dsp.window.fullscreen())

-- Move window within layout
hl.bind(key("SHIFT + h"),     hl.dsp.window.move({ direction = "left" }))
hl.bind(key("SHIFT + l"),     hl.dsp.window.move({ direction = "right" }))
hl.bind(key("SHIFT + k"),     hl.dsp.window.move({ direction = "up" }))
hl.bind(key("SHIFT + j"),     hl.dsp.window.move({ direction = "down" }))

-- Resize with keyboard
hl.bind(key("ALT + l"),       hl.dsp.window.resize({ x = 50,  y = 0,   relative = true }))
hl.bind(key("ALT + h"),       hl.dsp.window.resize({ x = -50, y = 0,   relative = true }))
hl.bind(key("ALT + k"),       hl.dsp.window.resize({ x = 0,   y = -50, relative = true }))
hl.bind(key("ALT + j"),       hl.dsp.window.resize({ x = 0,   y = 50,  relative = true }))

-- Resize script (2560-wide block on the ultrawide for OBS)
hl.bind(key("W"),             exec("~/.config/hypr/scripts/resize.sh"))

-- Cheat sheet
hl.bind(key("SHIFT + slash"), exec("~/.config/hypr/scripts/cheatsheet.sh"))

-- Zoom (was a second SUPER+Z bind in the old config; both fire, as before)
hl.bind(key("Z"),             exec('bash -c "echo zoom > /dev/udp/127.0.0.1/12345"'))

--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------
-- kitty opacity rule removed for performance (was 0.9 + blur)

hl.window_rule({ name = "suppress-maximize", match = { class = ".*" }, suppress_event = "maximize" })

hl.window_rule({
    name  = "loupe-overlay",
    match = { title = "^(Loupe Overlay)$" },
    float = true, pin = true, border_size = 0,
})

hl.window_rule({
    name  = "showmethekey-gui",
    match = { class = "^(one\\.alynx\\.showmethekey)$" },
    float = true,
})

hl.window_rule({
    name  = "showmethekey-overlay",
    match = { title = "^(.*Show Me The Key.*)$" },
    float = true, pin = true,
    move  = "1580 990",
    size  = "320 55",
})

hl.window_rule({
    name  = "handy-overlay",
    match = { class = "^(handy)$" },
    float = true, pin = true, border_size = 0,
})

-- termdown overlay: fixed 283x80 (matches font_size=32 in ~/.local/bin/termdown-float)
hl.window_rule({
    name  = "termdown-float",
    match = { class = "^(termdown-float)$" },
    float = true, pin = true,
    size  = "283 80",
    move  = "1613 61",
    border_size = 0, rounding = 12, no_blur = true,
    opacity = "1.0 1.0",
})

-- Fix some dragging issues with XWayland
hl.window_rule({
    name  = "fix-xwayland-drags",
    match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})

