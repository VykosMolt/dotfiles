-- Raw Hyprland. Look: vaxry's desktop without the blur. Notes in PLAN.md.

-- Run on the Intel GPU so the RTX can sleep. The NVIDIA card is only added when
-- a monitor hangs on its ports at login (HDMI, one of the USB-C ports).
local function sh(cmd)
    local p = io.popen(cmd)
    if not p then return "" end
    local out = p:read("*a"):gsub("%s+$", "")
    p:close()
    return out
end
local igpu = sh("readlink -f /dev/dri/by-path/pci-0000:00:02.0-card")
local dgpu = sh("readlink -f /dev/dri/by-path/pci-0000:02:00.0-card")
if igpu:match("^/dev/dri/card%d+$") then
    local gpus = igpu
    if dgpu:match("^/dev/dri/card%d+$")
        and sh("grep -lx connected /sys/class/drm/" .. dgpu:match("card%d+") .. "-*/status 2>/dev/null") ~= "" then
        gpus = gpus .. ":" .. dgpu
    end
    hl.env("AQ_DRM_DEVICES", gpus)
end

hl.env("XCURSOR_THEME", "breeze_cursors")
hl.env("XCURSOR_SIZE", "18")
hl.env("QT_QPA_PLATFORMTHEME", "kde") -- Qt apps keep the System Settings theme

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })
hl.monitor({ output = "eDP-1", mode = "2560x1600@165", position = "0x0", scale = 1.6,
    bitdepth = 10, cm = "srgb",  -- 10 bit all the time, Hyprland does not switch it for HDR
    sdr_max_luminance = 250 })   -- nits of normal content while in HDR

local kitty = "kitty" -- own config: ~/.config-hyprland/kitty

hl.on("hyprland.start", function()
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("waybar")
    hl.exec_cmd("dunst")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("/usr/lib/polkit-kde-authentication-agent-1")
    hl.exec_cmd("wl-paste --watch cliphist store")
end)

hl.config({
    general = {
        gaps_in     = 3,
        gaps_out    = 6,
        border_size = 1,
        col = {
            active_border   = "rgb(8c3b32)",
            inactive_border = "rgb(2b2727)",
        },
        resize_on_border = true,
        snap = { enabled = true },
        layout = "dwindle",
    },
    decoration = {
        rounding = 0,
        blur     = { enabled = false },
        shadow   = { enabled = false },
    },
    dwindle = { preserve_split = true },
    input = {
        kb_layout     = "hr",
        kb_model      = "pc105",
        accel_profile = "flat",
        follow_mouse  = 2, -- click to focus, like Plasma
        float_switch_override_focus = 0, -- also between floating and tiled
        touchpad      = { natural_scroll = true },
    },
    misc = {
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        background_color         = "rgb(1a1818)",
        font_family              = "Departure Mono",
        focus_on_activate        = true,
        key_press_enables_dpms   = true,
        mouse_move_enables_dpms  = true,
    },
    cursor    = { no_warps = true }, -- the pointer never jumps on focus, title bar buttons need that
    -- The desktop stays SDR, a fullscreen HDR game or video switches the panel. 3 also tells games that HDR is there.
    render    = {
        cm_auto_hdr = hl.decoration and 3 or 1, -- the pacman version only knows 1
        use_fp16    = 0, -- 10 bit is enough, this would cost the direct path to the screen
    },
    xwayland  = { force_zero_scaling = true }, -- sharp games, no upscaling
    ecosystem = { no_update_news = true, no_donation_nag = true },
})

-- Short and flat: no bounce, no zoom.
hl.curve("out", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.animation({ leaf = "global",     enabled = true, speed = 2,   bezier = "out" })
hl.animation({ leaf = "windowsIn",  enabled = true, speed = 2,   bezier = "out", style = "popin 95%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1,   bezier = "out", style = "popin 95%" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 1.5, bezier = "out", style = "fade" })

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

local function bind(keys, action, opts) hl.bind("SUPER + " .. keys, action, opts) end
local run = hl.dsp.exec_cmd

-- Same keys as the Plasma session.
bind("T", run(kitty))
bind("B", run(kitty .. " btop"))
bind("E", run("dolphin"))
bind("S", run("zeditor ~/.config/hypr/hyprland.lua")) -- this file is the settings app here
bind("D", run("pkill -x fuzzel || fuzzel"))
bind("V", run("cliphist list | fuzzel -d | cliphist decode | wl-copy"))
bind("W", run(kitty .. " --class wallpaper ~/.config/hypr/wallpaper"))
bind("Q", function() CLOSE(hl.get_active_window()) end)
bind("F", hl.dsp.window.fullscreen())
bind("Prior", hl.dsp.window.fullscreen({ mode = "maximized" }))
bind("L", run("loginctl lock-session"))
local power_menu = run([[case $(printf 'Log out\nSuspend\nReboot\nShut down' | fuzzel -d -l 4) in
    "Log out") hyprctl dispatch 'hl.dsp.exit()' ;;
    Suspend) systemctl suspend ;;
    Reboot) systemctl reboot ;;
    "Shut down") systemctl poweroff ;;
esac]])
bind("X", power_menu)
hl.bind("XF86PowerOff", power_menu)
bind("SHIFT + S", run("hyprscreenshot --notify --ocr eng+hrv --output-dir ~/Pictures/Screenshots"))
hl.bind("Print", run("hyprscreenshot --all --action copy,save --notify --output-dir ~/Pictures/Screenshots"))

-- Floating. One window: Super+Space or Super+middle click.
local function set_float(w, on, box)
    if w.floating == on then return end
    hl.dispatch(hl.dsp.window.float({ window = w, action = on and "on" or "off" }))
    if not on then return end
    if box then
        hl.dispatch(hl.dsp.window.resize({ window = w, x = box.size.x, y = box.size.y }))
        hl.dispatch(hl.dsp.window.move({ window = w, x = box.at.x, y = box.at.y }))
    else
        local m = w.monitor
        hl.dispatch(hl.dsp.window.resize({ window = w, x = math.floor(m.width / m.scale * 0.6), y = math.floor(m.height / m.scale * 0.65) }))
        hl.dispatch(hl.dsp.window.center({ window = w }))
    end
end
if hl.decoration then require("titlebar")(set_float, function(w) CLOSE(w) end) end
local function toggle_float()
    local w = hl.get_active_window()
    if w then set_float(w, not w.floating) end
end
bind("SPACE", toggle_float)
bind("mouse:274", toggle_float)

-- Whole workspace: Super+Shift+Space. New windows there float too.
local float_ws = {}
bind("SHIFT + SPACE", function()
    local ws = hl.get_active_workspace()
    if not ws then return end
    local f = float_ws[ws.id]
    if not f then
        f = { on = false, rule = hl.window_rule({ name = "float-ws-" .. ws.id, match = { workspace = tostring(ws.id) }, float = true, center = true }) }
        float_ws[ws.id] = f
    end
    f.on = not f.on
    f.rule:set_enabled(f.on)
    -- Read all positions first, the tiled rest moves as soon as one window floats.
    local boxes = {}
    for _, w in ipairs(hl.get_workspace_windows(ws.id)) do
        boxes[#boxes + 1] = { at = { x = w.at.x, y = w.at.y }, size = { x = w.size.x, y = w.size.y }, win = w }
    end
    for _, bx in ipairs(boxes) do set_float(bx.win, f.on, bx) end
end)
for d, v in pairs({ left = { -40, 0 }, right = { 40, 0 }, up = { 0, -40 }, down = { 0, 40 } }) do
    bind("CTRL + " .. d, hl.dsp.window.resize({ x = v[1], y = v[2], relative = true }), { repeating = true })
end
bind("J", hl.dsp.layout("togglesplit"))
bind("Tab", hl.dsp.focus({ last = true }))
hl.bind("ALT + Tab", function()
    hl.dispatch(hl.dsp.window.cycle_next())
    hl.dispatch(hl.dsp.window.alter_zorder({ mode = "top" }))
end)
for _, d in ipairs({ "left", "right", "up", "down" }) do
    bind(d, hl.dsp.focus({ direction = d }))
    bind("ALT + " .. d, hl.dsp.window.move({ direction = d }))
end
bind("SHIFT + left", hl.dsp.window.move({ direction = "left" }))
bind("SHIFT + right", hl.dsp.window.move({ direction = "right" }))

-- Minimize and bring back the last one, as in Plasma. Minimized windows wait on a hidden workspace.
local HIDDEN = "special:minimized"
local function minimize(w)
    if w then hl.dispatch(hl.dsp.window.move({ window = w, workspace = HIDDEN, follow = false })) end
end
-- Discord stops dead in a call once its window is gone, so closing it only puts it away.
function CLOSE(w)
    if w and w.class == "discord" and w.title:match("Discord$") then return minimize(w) end
    if w then hl.dispatch(hl.dsp.window.close({ window = w })) end
end
local function bring_back(w)
    local ws = hl.get_active_workspace()
    if not w or not ws then return end
    hl.dispatch(hl.dsp.window.move({ window = w, workspace = ws.id, follow = false }))
    hl.dispatch(hl.dsp.focus({ window = w }))
end
-- Opening an app again, or its tray icon, brings it back.
hl.on("window.urgent", function(w)
    if w.workspace and w.workspace.name == HIDDEN then bring_back(w) end
end)
local function restore()
    local last
    for _, w in ipairs(hl.get_workspace_windows(HIDDEN) or {}) do
        if not last or w.focus_history_id < last.focus_history_id then last = w end
    end
    bring_back(last)
end
bind("SHIFT + down", function() minimize(hl.get_active_window()) end)
bind("SHIFT + up", restore)
hl.on("window.minimize", function(w, on) if on then minimize(w) end end) -- minimize buttons of apps
for i = 1, 10 do
    bind(tostring(i % 10), hl.dsp.focus({ workspace = i }))
    bind("SHIFT + " .. i % 10, hl.dsp.window.move({ workspace = i, follow = false }))
end
bind("mouse_down", hl.dsp.focus({ workspace = "e+1" }))
bind("mouse_up", hl.dsp.focus({ workspace = "e-1" }))
bind("mouse:272", hl.dsp.window.drag(), { mouse = true })
bind("mouse:273", hl.dsp.window.resize(), { mouse = true })

local held = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume",  run("~/.config/hypr/osd volume 5%+"), held)
hl.bind("XF86AudioLowerVolume",  run("~/.config/hypr/osd volume 5%-"), held)
hl.bind("XF86AudioMute",         run("~/.config/hypr/osd mute"), { locked = true })
hl.bind("XF86AudioMicMute",      run("~/.config/hypr/osd mic"), { locked = true })
hl.bind("XF86MonBrightnessUp",   run("~/.config/hypr/osd brightness 5%+"), held)
hl.bind("XF86MonBrightnessDown", run("~/.config/hypr/osd brightness 5%-"), held)
hl.bind("SHIFT + XF86MonBrightnessUp",   run("~/.config/hypr/osd brightness 1%+"), held) -- as in Plasma
hl.bind("SHIFT + XF86MonBrightnessDown", run("~/.config/hypr/osd brightness 1%-"), held)
hl.bind("XF86AudioNext",  run("playerctl next"), { locked = true })
hl.bind("XF86AudioPrev",  run("playerctl previous"), { locked = true })
hl.bind("XF86AudioPlay",  run("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPause", run("playerctl play-pause"), { locked = true })

hl.window_rule({ name = "no-maximize-requests", match = { class = ".*" }, suppress_event = "maximize" })
hl.window_rule({
    name     = "xwayland-drags",
    match    = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})
hl.window_rule({ name = "wallpaper-picker", match = { class = "^wallpaper$" }, float = true, center = true, size = { 1100, 700 } })
hl.window_rule({
    name   = "small-tools-float",
    match  = { class = "^(org\\.pulseaudio\\.pavucontrol|pavucontrol|hyprpwcenter|blueman-.*|nm-connection-editor|org\\.kde\\.polkit-kde-authentication-agent-1|xdg-desktop-portal-.*)$" },
    float  = true,
    center = true,
})
