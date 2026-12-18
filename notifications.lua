local naughty = require("naughty")
local beautiful = require("beautiful")
local gears = require("gears")
local dpi = require("beautiful.xresources").apply_dpi

local config = naughty.config
config.padding = dpi(10)
config.spacing = dpi(8)

local defaults = config.defaults
defaults.margin = dpi(12)
defaults.icon_size = dpi(36)
defaults.max_width = dpi(360)
defaults.max_height = dpi(148)
defaults.bg = beautiful.bg_normal
defaults.fg = beautiful.fg_normal
defaults.border_color = beautiful.border_normal
defaults.shape = function(cr, width, height)
    gears.shape.rounded_rect(cr, width, height, dpi(11))
end

-- Keep critical notifications persistent.
local critical = config.presets.critical
critical.bg = beautiful.bg_urgent
critical.fg = beautiful.fg_normal
critical.border_color = beautiful.fg_urgent

-- Awesome 4.3 has no notification display signal. Wrap only creation so
-- naughty still owns expiry, D-Bus replacements, actions and stack layout.
local wibox = require("wibox")
local now = require("lgi").GLib.get_monotonic_time
local keyboard_icon = gears.filesystem.get_configuration_dir() .. "assets/kbd.svg"
local keyboard_id
local notify = naughty.notify

local function slide(box, from, to, duration, leaving)
    local start = now()
    box.x = from
    return gears.timer.start_new(1 / 60, function()
        local t = math.min(1, (now() - start) / (duration * 1000000))
        local progress = leaving and t * t or 1 - (1 - t)^3
        box.x = math.floor(from + (to - from) * progress + 0.5)
        if leaving and t == 1 then box.visible = false end
        return t < 1
    end)
end

local function animate(n, args, previous)
    local box = n.box
    local edge = n.screen.geometry.x + n.screen.geometry.width
    local preset = args.preset or config.presets.normal
    local bg = args.bg or preset.bg or defaults.bg
    local fg = args.fg or preset.fg or defaults.fg
    local entry
    if not previous then
        entry = slide(box, edge, box.x, 0.25, false)
    end
    local function detach()
        if entry and entry.started then entry:stop() end
        box:disconnect_signal("property::visible", n.on_hide)
    end
    n.detach_slide = detach
    function n.on_hide()
        if box.visible then return end
        detach()
        -- The original has already closed. Slide a non-interactive copy out.
        local copy = wibox {
            type = "notification", ontop = true, input_passthrough = true,
            x = box.x, y = box.y, width = box.width, height = box.height,
            border_color = box.border_color, border_width = box.border_width,
            shape = box.shape, bg = bg, fg = fg,
            widget = box:get_widget(), visible = true,
        }
        slide(copy, box.x, edge, 0.18, true)
    end
    box:connect_signal("property::visible", n.on_hide)
end

function naughty.notify(args)
    local keyboard = args and args.icon == keyboard_icon
    if keyboard then
        args.replaces_id = keyboard_id
        args.timeout = 1.4
        args.margin = dpi(9)
        args.icon_size = dpi(24)
        args.font = "DejaVu Sans Mono Bold 11"
        args.fg = beautiful.fg_focus
    end
    local previous = args and args.replaces_id and naughty.getById(args.replaces_id)
    local n = notify(args)
    if not n then return end
    if keyboard then
        keyboard_id = n.id
        n.textbox.forced_height = n.size_info.icon_h
        n.textbox.valign = "center"
    end
    if previous and previous.detach_slide then previous.detach_slide() end
    if n.box.visible and n.position:match("right$") then
        animate(n, args, previous)
    end
    return n
end
