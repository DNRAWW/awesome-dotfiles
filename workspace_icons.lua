local awful = require("awful")
local gears = require("gears")
local wibox = require("wibox")
local beautiful = require("beautiful")
local dpi = require("beautiful.xresources").apply_dpi

local function buttons(modkey)
    return gears.table.join(
        awful.button({ }, 1, function(t) t:view_only() end),
        awful.button({ modkey }, 1, function(t)
                if client.focus then
                    client.focus:move_to_tag(t)
                end
            end),
        awful.button({ }, 3, awful.tag.viewtoggle),
        awful.button({ modkey }, 3, function(t)
                if client.focus then
                    client.focus:toggle_tag(t)
                end
            end),
        awful.button({ }, 4, function(t) awful.tag.viewnext(t.screen) end),
        awful.button({ }, 5, function(t) awful.tag.viewprev(t.screen) end)
    )
end

local function update(item, t)
    local names, seen, icons = {}, {}, wibox.layout.fixed.horizontal()
    icons.spacing = dpi(3)
    for _, c in ipairs(t:clients()) do
        local name = c.class or c.instance or "?"
        if not seen[name] and not c.skip_taskbar and not c.transient_for then
            seen[name] = true
            names[#names + 1] = name
            if #names <= 3 then
                local icon
                if #c.icon_sizes > 0 then
                    icon = awful.widget.clienticon(c)
                else
                    icon = wibox.widget.textbox(name:match("^.[\128-\191]*"))
                    icon.align = "center"
                end
                icon.forced_width = dpi(17)
                icons:add(icon)
            end
        end
    end

    local accent = t.urgent and beautiful.fg_urgent or beautiful.fg_focus
    item.bg = t.selected and beautiful.bg_focus or (#names > 0 and "#FFFFFF0B" or "#00000000")
    item.shape_border_color = accent
    item.shape_border_width = (t.selected or t.urgent) and dpi(1) or 0
    if #names == 0 then
        local number = wibox.widget.textbox()
        number.font = beautiful.taglist_text_font
        number.align = "center"
        number.forced_width = dpi(12)
        local color = (t.selected or t.urgent) and accent or beautiful.taglist_fg_empty
        number:set_markup("<span foreground='" .. color .. "'>" .. t.index .. "</span>")
        icons:add(number)
    elseif #names > 3 then
        icons:add(wibox.widget.textbox("+" .. (#names - 3)))
    end
    item:set_widget(wibox.container.margin(icons, dpi(5), dpi(5), dpi(3), dpi(3)))
    item.tip.text = "Стол " .. t.index .. "  ·  " ..
        (#names > 0 and table.concat(names, ", ") or "Пусто")
end

return function(s, modkey)
    return awful.widget.taglist {
        screen = s,
        filter = awful.widget.taglist.filter.all,
        buttons = buttons(modkey),
        style = { spacing = dpi(4) },
        widget_template = {
            widget = wibox.container.background,
            shape = function(cr, w, h) gears.shape.rounded_rect(cr, w, h, dpi(8)) end,
            create_callback = function(item, t)
                item.tip = awful.tooltip({ objects = {item}, delay_show = 0.4 })
                update(item, t)
            end,
            update_callback = update,
        },
    }
end
