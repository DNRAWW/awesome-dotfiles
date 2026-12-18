local awful = require("awful")
local gears = require("gears")

local previous, pending

local function is_keepass(c)
    return c.class == "KeePassXC" and c.type == "normal" and not c.transient_for
end

local function show(c)
    previous.target = c
    previous.screen = c.screen
    previous.tags = c.screen.selected_tags
    previous.minimized = c.minimized
    c:jump_to()
end

local function restore()
    local state = previous
    previous = nil
    if state.minimized then state.target.minimized = true end
    if state.screen.valid and state.target.screen == state.screen then
        awful.tag.viewmore(state.tags, state.screen)
    end
    -- Let awful.autofocus finish processing the tag change first.
    gears.timer.delayed_call(function()
        if state.client and state.client.valid then
            state.client:jump_to()
        elseif state.origin.valid then
            awful.screen.focus(state.origin)
        end
    end)
end

client.connect_signal("manage", function(c)
    if not pending or not is_keepass(c) then return end
    pending:stop()
    pending = nil
    for s in screen do
        if s.outputs["HDMI-0"] and s.tags[2] then
            c:move_to_tag(s.tags[2])
            break
        end
    end
    show(c)
end)

local function toggle()
    if pending then return end
    if previous and previous.target and previous.target == client.focus then
        return restore()
    end
    previous = { client = client.focus, origin = awful.screen.focused() }
    for _, c in ipairs(client.get()) do
        if is_keepass(c) then
            if c == client.focus then
                previous = nil
                return awful.client.focus.history.previous()
            end
            return show(c)
        end
    end

    local pid = awful.spawn("keepassxc", false)
    if type(pid) ~= "number" then
        gears.debug.print_warning(tostring(pid))
        return
    end
    pending = gears.timer.start_new(10, function()
        pending, previous = nil, nil
        return false
    end)
end

return awful.key({ "Mod4" }, "#38", toggle,
    { description = "Switch to KeePassXC and back", group = "app" })
