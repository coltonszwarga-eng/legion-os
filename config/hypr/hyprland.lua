-- Calm, low-power Hyprland config (Lua format, Hyprland 0.55+).
-- Mirror of hyprland.conf for older versions. Syntax follows Hyprland's own
-- example/hyprland.lua. Untested on hardware: check `hyprctl configerrors`.

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

local term       = "foot"
local menu       = "fuzzel"
local files      = "thunar"
local browser    = "firefox"
local claude     = "firefox --new-window https://claude.ai/new"
local claudecode = "foot -e claude"

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

hl.on("hyprland.start", function ()
    hl.exec_cmd("swaybg -c 14171c")
    hl.exec_cmd("waybar")
    hl.exec_cmd("mako")
    hl.exec_cmd("hypridle")
    hl.exec_cmd('sh -c "sleep 3; power-mode auto"')
end)

-- Efficiency: no blur, no shadows, no animations. Nothing for the GPU to redraw.
hl.config({
    general = {
        gaps_in     = 4,
        gaps_out    = 8,
        border_size = 1,
        col = {
            active_border   = "rgb(8fb5a8)",
            inactive_border = "rgb(2a2f38)",
        },
        layout = "dwindle",
    },

    decoration = {
        rounding = 8,
        shadow   = { enabled = false },
        blur     = { enabled = false },
    },

    animations = { enabled = false },

    dwindle = { preserve_split = true },

    misc = {
        vfr                      = true,
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        force_default_wallpaper  = 0,
        key_press_enables_dpms   = true,
        mouse_move_enables_dpms  = true,
    },

    input = {
        kb_layout    = "us",
        follow_mouse = 1,
        touchpad     = { natural_scroll = true },
    },
})

local mod = "SUPER"

hl.bind(mod .. " + Return",         hl.dsp.exec_cmd(term))
hl.bind(mod .. " + space",          hl.dsp.exec_cmd(menu))
hl.bind(mod .. " + E",              hl.dsp.exec_cmd(files))
hl.bind(mod .. " + B",              hl.dsp.exec_cmd(browser))
hl.bind(mod .. " + M",              hl.dsp.exec_cmd("voice-cmd"))
hl.bind(mod .. " + H",              hl.dsp.exec_cmd("qs -c home"))
hl.bind(mod .. " + C",              hl.dsp.exec_cmd(claude))
hl.bind(mod .. " + SHIFT + C",      hl.dsp.exec_cmd(claudecode))
hl.bind(mod .. " + Q",              hl.dsp.window.close())
hl.bind(mod .. " + F",              hl.dsp.window.fullscreen())
hl.bind(mod .. " + V",              hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + L",              hl.dsp.exec_cmd("loginctl lock-session"))
hl.bind(mod .. " + P",              hl.dsp.exec_cmd("power-mode cycle"))
hl.bind(mod .. " + SHIFT + S",      hl.dsp.exec_cmd('grim -g "$(slurp)" - | wl-copy'))
hl.bind(mod .. " + SHIFT + E",      hl.dsp.exit())

hl.bind(mod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mod .. " + down",  hl.dsp.focus({ direction = "down" }))

for i = 1, 5 do
    hl.bind(mod .. " + " .. i,           hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. i,   hl.dsp.window.move({ workspace = i }))
end

hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true })
hl.bind("XF86MonBrightnessUp",  hl.dsp.exec_cmd("brightnessctl set 5%+"),                          { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown",hl.dsp.exec_cmd("brightnessctl set 5%-"),                          { locked = true, repeating = true })
