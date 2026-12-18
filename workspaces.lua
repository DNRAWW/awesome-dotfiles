local awful = require("awful")
local gears = require("gears")
local home = os.getenv("HOME")

-- One entry per application. Match WM_CLASS without relying on window titles.
local apps = {
    { output = "HDMI-0", tag = 1, class = "v2rayn", cmd = { "/usr/bin/v2rayn" } },
    { output = "HDMI-0", tag = 2, class = "kitty", cmd = { home .. "/.local/bin/kitty" } },
    { output = "HDMI-0", tag = 2, class = "keepassxc", cmd = { "keepassxc" } },
    { output = "HDMI-0", tag = 3, class = "obsidian", cmd = { "gtk-launch", "obsidian" } },
    { output = "DP-0", tag = 1, class = "brave-browser", cmd = { "brave-browser" } },
    { output = "DP-0", tag = 3, class = "com.microsoft.vscode", cmd = { "code" } },
    { output = "DP-0", tag = 4, class = "telegramdesktop", cmd = { home .. "/Downloads/Telegram/Telegram" } },
}

local function output_screen(output)
    for s in screen do
        if s.outputs[output] then return s end
    end
    return screen.primary
end

local function app_class(c)
    if c.type ~= "normal" or c.transient_for then return end
    local class = (c.class or ""):lower()
    if class == "code" then return "com.microsoft.vscode" end
    return class
end

-- A root-window property survives awesome.restart() and expires with X11.
local marker = "_AWESOME_GRAPHITE_APPS_STARTED"
awesome.register_xproperty(marker, "string")

return function()
    if awesome.get_xproperty(marker) == "yes" then return end
    awful.screen.focus(screen.primary)
    local running, pending = {}, {}
    for _, c in ipairs(client.get()) do
        local class = app_class(c)
        if class then running[class] = true end
    end

    -- Consume only the first matching main window. Later manual launches
    -- use the regular rules, even if an application opens multiple windows.
    local function place(c, props)
        local class = app_class(c)
        local app = pending[class]
        if not app then return end
        local s = output_screen(app.output)
        props.screen, props.tag = s, s.tags[app.tag]
        -- The primary screen may still be empty when the session starts.
        props.focus = s == screen.primary and mouse.screen == s and props.tag.selected
        props.switch_to_tags = false
        pending[class] = nil
    end

    local source = "graphite.session_start"
    assert(awful.rules.add_rule_source(source, place, {}, { "awful.rules" }))
    gears.timer.start_new(60, function()
        awful.rules.remove_rule_source(source)
        return false
    end)

    awesome.set_xproperty(marker, "yes")
    for _, app in ipairs(apps) do
        if not running[app.class] then
            pending[app.class] = app
            local pid = awful.spawn(app.cmd, false)
            if type(pid) ~= "number" then
                pending[app.class] = nil
                gears.debug.print_warning(app.class .. ": " .. tostring(pid))
            end
        end
    end
end
