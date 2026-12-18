local beautiful = require("beautiful")
local gears = require("gears")
local wibox = require("wibox")
local base = wibox.widget.base
local dpi = require("beautiful.xresources").apply_dpi

return function(s, clock, keyboard, cpu, volume, power)
    local bar = s.mywibox
    local gap, radius = dpi(9), dpi(11)
    local pad = beautiful.panel_spacing or dpi(12)
    local function block(widget)
        return wibox.container.margin(widget, pad, pad)
    end

    local left = block(wibox.layout.fixed.horizontal(s.mytaglist, s.mypromptbox))
    local center = block(clock)
    local status = wibox.layout.fixed.horizontal(
        wibox.layout.fixed.horizontal(s.mytasklist, s.systray), cpu, keyboard, volume, power
    )
    status.spacing = pad
    local right = block(status)
    local row = wibox.layout.align.horizontal(left, center, right)

    -- Use the same geometry for widget placement and the X11 window shape.
    -- The gaps stay transparent and clickable even without a compositor.
    local previous
    function row:layout(context, width, height)
        local middle = base.fit_widget(self, context, center, width, height)
        local x = math.floor((width - middle) / 2)
        local limit = math.max(0, x - gap)
        local l = base.fit_widget(self, context, left, limit, height)
        local r = base.fit_widget(self, context, right, limit, height)
        l, r = math.min(limit, l), math.min(limit, r)
        local key = table.concat({width, height, l, middle, r}, ":")
        if key ~= previous then
            previous = key
            bar.shape = function(cr)
                local function island(offset, size)
                    if size <= 0 then return end
                    cr:save()
                    cr:translate(offset + gap, gap)
                    cr:new_sub_path()
                    gears.shape.rounded_rect(cr, size, height, radius)
                    cr:restore()
                end
                island(0, l)
                island(x, middle)
                island(width - r, r)
            end
        end
        return {
            base.place_widget_at(left, 0, 0, l, height),
            base.place_widget_at(center, x, 0, middle, height),
            base.place_widget_at(right, width - r, 0, r, height),
        }
    end

    bar.widget = wibox.container.margin(row, gap, gap, gap, 0)
end
