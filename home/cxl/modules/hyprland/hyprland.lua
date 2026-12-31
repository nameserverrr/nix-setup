-- Checked with: Hyprland --verify-config
-- Every option: https://wiki.hypr.land/configuring/

---- Monitors: same layout as in Plasma ----
hl.monitor({ output = "DP-4",     mode = "1920x1080@240",   position = "1221x0",    scale = 1 })
hl.monitor({ output = "DP-3",     mode = "1920x1080@74.99", position = "2461x1080", scale = 1 })
hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@60",    position = "0x1080",    scale = 1 })
hl.monitor({ output = "",         mode = "preferred",       position = "auto",      scale = 1 })

hl.workspace_rule({ workspace = "1", monitor = "DP-4",     default = true })
hl.workspace_rule({ workspace = "2", monitor = "DP-3",     default = true })
hl.workspace_rule({ workspace = "3", monitor = "HDMI-A-1", default = true })

---- Start the bar, dock, wallpaper and helpers ----
hl.on("hyprland.start", function()
    hl.exec_cmd("hypr-session")
end)

---- Environment: KDE apps keep their theme and "Open with" list ----
hl.env("XCURSOR_THEME", "WhiteSur-cursors")
hl.env("XCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORMTHEME", "kde")
hl.env("XDG_MENU_PREFIX", "plasma-")
hl.env("NIXOS_OZONE_WL", "1")

---- Look ----
hl.config({
    general = {
        gaps_in     = 5,
        gaps_out    = 10,
        border_size = 0,
        resize_on_border = true,
        -- Show the resize pointer only right at the edge of a window.
        extend_border_grab_area = 5,
        layout           = "dwindle",
        -- Dragged windows cling to screen edges and each other when close.
        snap = { enabled = true, monitor_gap = 12, window_gap = 12 },
    },
    decoration = {
        rounding = 16,
        shadow = {
            enabled      = true,
            range        = 20,
            render_power = 3,
            color        = "rgba(00000066)",
        },
        blur = {
            enabled = true,
            size    = 6,
            passes  = 3,
        },
    },
    dwindle = {
        preserve_split = true,
    },
    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo   = true,
    },
    -- No "what's new" or donation popups at login.
    ecosystem = {
        no_update_news  = true,
        no_donation_nag = true,
    },
    input = {
        kb_layout    = "gb",
        follow_mouse = 1,
    },
})

hl.curve("smooth", { type = "bezier", points = { {0.23, 1}, {0.32, 1} } })
hl.animation({ leaf = "windows",    enabled = true, speed = 4, bezier = "smooth", style = "popin 90%" })
hl.animation({ leaf = "border",     enabled = true, speed = 5, bezier = "smooth" })
hl.animation({ leaf = "fade",       enabled = true, speed = 3, bezier = "smooth" })
hl.animation({ leaf = "layers",     enabled = true, speed = 3, bezier = "smooth", style = "fade" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 4, bezier = "smooth", style = "slide" })

---- Liquid glass, or plain blur if the plugin is off ----
if hl.plugin.hyprglass then
    local glass = hl.plugin.hyprglass
    glass.preset("window", { inherits = "pomme", blur_strength = 2.0, edge_thickness_px = 18 })
    glass.preset("panel",  { inherits = "pomme", blur_strength = 0.6, edge_thickness_px = 14,
        dark = { brightness = 1.05, adaptive_dim = 0.25, saturation = 1.1 } })
    glass.preset("sheet",  { inherits = "pomme", blur_strength = 1.8, edge_thickness_px = 22,
        dark = { brightness = 1.15, adaptive_dim = 0.45, saturation = 1.3 } })
    glass.config({
        default_theme  = "dark",
        default_preset = "window",
        layers = { enabled = true },
    })
    glass.layer("waybar",        { preset = "panel", mask_mode = "contour", mask_threshold = 0.1 })
    glass.layer("rofi",          { preset = "sheet", mask_mode = "contour", mask_threshold = 0.1 })
    glass.layer("notifications", { preset = "panel", mask_mode = "contour", mask_threshold = 0.1 })
    -- The dock's window is taller than the dock, to leave room for big icons.
    glass.layer("hyprland-dock", { preset = "panel", shape = { inset = { 93, 0, 8, 0 }, radius = 20 } })
else
    hl.layer_rule({
        name  = "blur",
        match = { namespace = "^(hyprland-dock|waybar|rofi|notifications)$" },
        blur         = true,
        ignore_alpha = 0.04,
    })
end

---- Title bars with close, send to back and maximise buttons ----
-- Apps that draw their own window buttons, so they do not get a second set.
local OWN_BUTTONS = { "discord", "firefox", "code", "chromium-browser", "google-chrome", "brave-browser", "steam" }
local title_bar = 0
if hl.plugin.hyprbars then
    title_bar = 30
    hl.window_rule({
        name  = "own-buttons",
        match = { class = "^(" .. table.concat(OWN_BUTTONS, "|") .. ")$" },
        ["hyprbars:no_bar"] = true,
    })
    hl.config({ plugin = { hyprbars = {
        bar_height                 = title_bar,
        bar_color                  = "rgba(14171cd9)",
        ["col.text"]               = "rgba(ffffffdd)",
        bar_text_font              = "Inter",
        bar_text_size              = 11,
        bar_text_weight            = 600,
        bar_buttons_alignment      = "left",
        bar_padding                = 13,
        bar_button_padding         = 8,
        bar_part_of_window         = true,
        icon_on_hover              = true,
        on_double_click            = [[hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })']],
    } } })
    local function button(color, icon, action)
        hl.plugin.hyprbars.add_button({
            bg_color = color, fg_color = "rgb(3a3a3a)", size = 14, icon = icon,
            action = "hyprctl dispatch '" .. action .. "'",
        })
    end
    button("rgb(ff5f57)", "󰅖", "hl.dsp.window.close()")
    -- Yellow sends the window behind the others.
    button("rgb(febc2e)", "󰉧", [[hl.dsp.window.alter_zorder({ mode = "bottom" })]])
    button("rgb(28c840)", "󰁌", [[hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })]])
end

---- Windows ----
-- Windows stay where you put them instead of being tiled. Super+T tiles one.
hl.window_rule({
    name  = "free-windows",
    match = { class = ".*" },
    float = true,
    persistent_size = true,
})
-- Terminals open small when they have no size to go by.
hl.window_rule({
    name  = "terminal-size",
    match = { class = "^(kitty|org.kde.konsole)$" },
    size  = "1000 640",
})
-- A hint of glass on KDE apps. Everything else stays solid.
hl.window_rule({
    name  = "see-through",
    match = { class = "^(org.kde..*|systemsettings|org.pulseaudio.pavucontrol)$" },
    opacity = "0.96 0.94 1.0",
})

---- Snapping: halves, quarters and full size ----
local GAP = 10

local function bar_height(window)
    for _, class in ipairs(OWN_BUTTONS) do
        if window.class == class then return 0 end
    end
    return title_bar
end

-- The space for a window between bar and dock, below its own title bar.
local function space(screen, window)
    local used, title_bar = screen.reserved, bar_height(window)
    return {
        left   = math.floor(screen.x + used.left + GAP),
        top    = math.floor(screen.y + used.top + GAP + title_bar),
        right  = math.floor(screen.x + screen.width / screen.scale - used.right - GAP),
        bottom = math.floor(screen.y + screen.height / screen.scale - used.bottom - GAP),
    }
end

local function place(window, left, top, right, bottom)
    local target = "address:" .. window.address
    if not window.floating then
        hl.dispatch(hl.dsp.window.float({ window = target, action = "enable" }))
    end
    hl.dispatch(hl.dsp.window.resize({ window = target, x = right - left, y = bottom - top }))
    hl.dispatch(hl.dsp.window.move({ window = target, x = left, y = top }))
end

-- Keeps a window clear of the bar and dock, so its buttons can be reached.
local function fit(window)
    if not window or not window.floating or not window.monitor or window.fullscreen ~= 0 then return end
    local area = space(window.monitor, window)
    local w = math.min(window.size.x, area.right - area.left)
    local h = math.min(window.size.y, area.bottom - area.top)
    local x = math.max(area.left, math.min(window.at.x, area.right - w))
    local y = math.max(area.top, math.min(window.at.y, area.bottom - h))
    if w ~= window.size.x or h ~= window.size.y or x ~= window.at.x or y ~= window.at.y then
        place(window, x, y, x + w, y + h)
    end
end
hl.on("window.open", function(window)
    if not window then return end
    local address = "address:" .. window.address
    -- Some apps pick their size a moment after opening.
    for _, delay in ipairs({ 30, 400 }) do
        hl.timer(function() fit(hl.get_window(address)) end, { timeout = delay, type = "oneshot" })
    end
end)

-- Bring a window to the front when it is picked from the dock or keyboard.
-- Focus that only follows the mouse (reason 1) leaves the order alone.
hl.on("window.active", function(window, reason)
    if window and window.floating and reason ~= 1 then
        hl.dispatch(hl.dsp.window.alter_zorder({ mode = "top", window = "address:" .. window.address }))
    end
end)

local function near(a, b) return math.abs(a - b) <= 4 end

-- Which half a window was snapped to, by address.
local halves = {}

-- The side a window fills, or nil once it has been moved away.
local function side_of(window, area)
    local side = halves[window.address]
    if not side or not window.floating then return end
    -- Dragging the divider can shift the height a little, so allow for that.
    if math.abs(window.at.y - area.top) > 80 then return end
    if side == "left" and near(window.at.x, area.left) then return side end
    if side == "right" and near(window.at.x + window.size.x, area.right) then return side end
end

-- The window filling the other half of the same screen.
local function neighbour(window, side)
    for _, other in ipairs(hl.get_workspace_windows(window.workspace)) do
        local its_side = other.address ~= window.address and side_of(other, space(window.monitor, other))
        if its_side and its_side ~= side then return other end
    end
end

-- Snaps to a half, or to whatever the window on the other side leaves free.
local function snap_half(window, screen, side)
    local area = space(screen, window)
    local middle = math.floor((area.left + area.right) / 2)
    local left_end, right_start = middle - GAP / 2, middle + GAP / 2
    local other = neighbour(window, side)
    if other then
        left_end, right_start = other.at.x - GAP, other.at.x + other.size.x + GAP
    end
    halves[window.address] = side
    if side == "left" then place(window, area.left, area.top, left_end, area.bottom)
    else place(window, right_start, area.top, area.right, area.bottom) end
end

-- Snaps to part of the screen, as fractions from 0 to 1.
local function snap_part(window, screen, x, y, w, h)
    local area, title_bar = space(screen, window), bar_height(window)
    local width = area.right - area.left + GAP
    local height = area.bottom - area.top + GAP + title_bar
    local left, top = math.floor(area.left + width * x), math.floor(area.top + height * y)
    halves[window.address] = nil
    place(window, left, top, math.floor(left + width * w - GAP), math.floor(top + height * h - GAP - title_bar))
end

local function with_window(action)
    return function()
        local window = hl.get_active_window()
        if window and window.monitor and window.fullscreen == 0 then action(window, window.monitor) end
    end
end

-- Runs when a window is dropped after a drag. Sides give halves, corners
-- quarters, and anywhere on the top bar fills the space between bar and dock.
function window_dropped()
    local window, pointer, screen = hl.get_active_window(), hl.get_cursor_pos(), hl.get_monitor_at_cursor()
    if not (window and pointer and screen) or window.fullscreen ~= 0 then return end
    local x, y = pointer.x - screen.x, pointer.y - screen.y
    local w, h = screen.width / screen.scale, screen.height / screen.scale
    local side = x <= 20 and "left" or x >= w - 20 and "right"
    if side and (y < h * 0.12 or y > h * 0.88) then
        snap_part(window, screen, side == "left" and 0 or 0.5, y < h / 2 and 0 or 0.5, 0.5, 0.5)
    elseif side then snap_half(window, screen, side)
    elseif y <= math.max(screen.reserved.top, 8) then snap_part(window, screen, 0, 0, 1, 1)
    else
        -- Dropped behind the top bar or dock: nudge the title bar into reach.
        local area = space(screen, window)
        local reachable = math.max(area.top, math.min(window.at.y, area.bottom - 60))
        if reachable ~= window.at.y then
            hl.dispatch(hl.dsp.window.move({
                window = "address:" .. window.address, x = window.at.x, y = reachable }))
        end
    end
end

-- After one half is resized, the other half takes up the rest.
local match_neighbour = with_window(function(window, screen)
    local area = space(screen, window)
    local side = side_of(window, area)
    local other = side and neighbour(window, side)
    if not other then return end
    -- Leave room for the other window, and go back to full height.
    local left, right = window.at.x, window.at.x + window.size.x
    if side == "left" then right = math.min(right, area.right - 300)
    else left = math.max(left, area.left + 300) end
    place(window, left, area.top, right, area.bottom)
    hl.timer(function()
        local moved = hl.get_window("address:" .. other.address)
        if moved then snap_half(moved, screen, side == "left" and "right" or "left") end
    end, { timeout = 40, type = "oneshot" })
end)
local function later(action)
    return function() hl.timer(action, { timeout = 40, type = "oneshot" }) end
end

-- Apps with their own title bar are dragged by the app, so compare where the
-- window was when the button went down.
local pressed
hl.bind("mouse:272", function()
    local window = hl.get_active_window()
    pressed = window and { address = window.address, x = window.at.x, y = window.at.y, w = window.size.x, h = window.size.y }
end, { non_consuming = true })
hl.bind("mouse:272", later(function()
    local window, before = hl.get_active_window(), pressed
    pressed = nil
    if not (window and before) or window.address ~= before.address then return end
    if window.size.x ~= before.w or window.size.y ~= before.h then match_neighbour()
    elseif window.at.x ~= before.x or window.at.y ~= before.y then window_dropped() end
end), { release = true, non_consuming = true })
hl.bind("SUPER + mouse:273", later(match_neighbour), { release = true, non_consuming = true })
hl.bind("SUPER + mouse:272", later(function() window_dropped() end), { release = true, non_consuming = true })

---- Keys. SUPER is the Windows key ----
local function run(keys, command, flags)
    hl.bind(keys, hl.dsp.exec_cmd(command), flags)
end

run("SUPER + Return",    "kitty")
run("CTRL + ALT + T",    "kitty")
run("SUPER + Space",     "rofi -show drun")
run("SUPER + A",         "hypr-launchpad")
-- Tapping Super alone. Holding it for another shortcut does not count.
run("Super_L",           "hypr-launchpad", { release = true })
run("SUPER + E",         "dolphin")
run("SUPER + B",         "firefox")
run("SUPER + SHIFT + V", "hypr-clipboard")
run("SUPER + L",         "loginctl lock-session")
run("SUPER + Escape",    "hypr-power")
run("Print",             "hypr-screenshot")
run("SUPER + SHIFT + S", "hypr-screenshot area")

-- Copy, paste and cut with the same keys everywhere. Terminals need Shift too.
for _, key in ipairs({ "C", "V", "X" }) do
    hl.bind("SUPER + " .. key, function()
        local window = hl.get_active_window()
        if not window then return end
        local terminal = window.class == "kitty" or window.class == "org.kde.konsole"
        hl.dispatch(hl.dsp.send_shortcut({
            mods = terminal and "CTRL SHIFT" or "CTRL", key = key, window = "address:" .. window.address }))
    end)
end

-- Show the desktop: switches every screen to an empty workspace, and back.
local before_desktop = {}
hl.bind("SUPER + D", function()
    local focused = hl.get_active_monitor()
    local screens, showing = hl.get_monitors(), false
    for _, screen in ipairs(screens) do
        if screen.active_workspace.name:match("^desktop%-") then showing = true end
    end
    for _, screen in ipairs(screens) do
        local current = screen.active_workspace.name
        local target = "name:desktop-" .. screen.name
        if showing then
            target = before_desktop[screen.name]
            -- Bring along anything opened while the desktop was showing.
            if target and current:match("^desktop%-") then
                for _, window in ipairs(hl.get_workspace_windows("name:" .. current)) do
                    hl.dispatch(hl.dsp.window.move({
                        window = "address:" .. window.address, workspace = target, follow = false }))
                end
            else
                target = nil
            end
        else
            before_desktop[screen.name] = screen.active_workspace.addressable_name
        end
        if target then
            hl.dispatch(hl.dsp.focus({ monitor = screen.name }))
            hl.dispatch(hl.dsp.focus({ workspace = target }))
        end
    end
    if focused then hl.dispatch(hl.dsp.focus({ monitor = focused.name })) end
end)

hl.bind("SUPER + Q", hl.dsp.window.close())
hl.bind("ALT + F4",  hl.dsp.window.close())
hl.bind("SUPER + T", hl.dsp.window.float({ action = "toggle" }))
hl.bind("SUPER + F", hl.dsp.window.fullscreen())
hl.bind("SUPER + J", hl.dsp.layout("togglesplit"))

for _, direction in ipairs({ "left", "right", "up", "down" }) do
    hl.bind("SUPER + SHIFT + " .. direction, hl.dsp.focus({ direction = direction }))
end
hl.bind("SUPER + left", with_window(function(w, s) snap_half(w, s, "left") end))
hl.bind("SUPER + right", with_window(function(w, s) snap_half(w, s, "right") end))
hl.bind("SUPER + up", with_window(function(w, s) snap_part(w, s, 0, 0, 1, 1) end))
hl.bind("SUPER + down", with_window(function(w, s) snap_part(w, s, 0.2, 0.12, 0.6, 0.76) end))

for i = 1, 10 do
    local key = i % 10
    hl.bind("SUPER + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

hl.bind("SUPER + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })

run("XF86AudioRaiseVolume", "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+", { locked = true, repeating = true })
run("XF86AudioLowerVolume", "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-",      { locked = true, repeating = true })
run("XF86AudioMute",        "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle",     { locked = true })
run("XF86AudioPlay",        "playerctl play-pause",                           { locked = true })
run("XF86AudioNext",        "playerctl next",                                 { locked = true })
run("XF86AudioPrev",        "playerctl previous",                             { locked = true })
