local awful = require("awful")
local gears = require("gears")
local dpi = require("beautiful.xresources").apply_dpi

local class = "GraphiteScratchpad"
local pending

local function show(c, s)
    local area = s.workarea
    local width = math.floor(area.width * 0.72)
    c:move_to_tag(s.selected_tag)
    c.minimized = false
    c:geometry({
        x = area.x + math.floor((area.width - width) / 2) - c.border_width,
        y = area.y + dpi(10),
        width = width,
        height = math.floor(area.height * 0.48),
    })
    c:emit_signal("request::activate", "scratchpad", { raise = true })
end

local rule = {
    rule = { class = class, type = "normal" },
    properties = {
        floating = true, ontop = true, skip_taskbar = true,
        size_hints_honor = false, focus = false,
    },
    callback = function(c)
        if pending then
            pending:stop()
            pending = nil
            show(c, awful.screen.focused())
        end
    end,
}

local function toggle()
    local s = awful.screen.focused()
    for _, c in ipairs(client.get()) do
        if c.class == class and c.type == "normal" then
            if c.screen == s and c:isvisible() then
                c.minimized = true
            else
                show(c, s)
            end
            return
        end
    end

    -- Ignore repeated presses while Kitty creates its first window.
    if pending then return end
    local pid = awful.spawn({ os.getenv("HOME") .. "/.local/bin/kitty", "--class", class }, false)
    if type(pid) ~= "number" then
        gears.debug.print_warning(tostring(pid))
        return
    end
    pending = gears.timer.start_new(10, function()
        pending = nil
        return false
    end)
end

return {
    rule = rule,
    key = awful.key({ "Mod4" }, "#49", toggle,
        { description = "Toggle scratchpad terminal", group = "app" }),
}
