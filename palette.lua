local awful = require("awful")
local gears = require("gears")
local GLib = require("lgi").GLib
local home = os.getenv("HOME")
local bin = home .. "/.local/bin/"

local function launch(...)
    local cmd = {...}
    return function() awful.spawn(cmd, false) end
end

local ssh = launch(bin .. "rofi-ssh")
local commands = {
    { "SSH Manager", "Super + S", ssh },
    { "Docker Manager", "Super + D", launch(bin .. "rofi-docker") },
    { "KeePassXC", "Super + A", function() require("keepass")[1]:emit_signal("press") end },
    { "Scratchpad · терминал", "Super + `", function() require("scratchpad").key[1]:emit_signal("press") end },
    { "Kitty · новый терминал", "Super + Enter", launch(bin .. "kitty") },
    { "Приложения", "Super + P", launch("rofi", "-show", "drun", "-display-drun", "❯") },
    { "Окна · поиск", "", launch("rofi", "-show", "window") },
    { "Nautilus · файлы", "", launch("nautilus", "--new-window") },
    { "Obsidian · заметки", "", launch("gtk-launch", "obsidian") },
    { "VS Code", "", launch("code") },
    { "Снимок области", "Super + Shift + S", launch("flameshot", "gui", "--clipboard", "--accept-on-select") },
    { "Системный трей", "Super + Shift + T", function()
        local tray = awful.screen.focused().systray
        tray.visible = not tray.visible
    end },
    { "AwesomeWM · открыть конфигурацию", "", launch("code", gears.filesystem.get_configuration_dir()) },
    { "AwesomeWM · перезапустить", "Super + Shift + R", awesome.restart },
}

local function palette()
    local rows = {}
    for i, cmd in ipairs(commands) do
        rows[i] = cmd[1] .. '    <span foreground="#ABA2B4" size="small">' .. cmd[2] .. '</span>'
    end
    local input = GLib.shell_quote(table.concat(rows, "\n"))
    awful.spawn.easy_async_with_shell("printf '%s\\n' " .. input ..
        " | rofi -dmenu -i -no-custom -no-show-icons -markup-rows -format i -p 'Команды'" ..
        " -theme-str 'window { width: 680px; } listview { lines: 10; }'",
        function(stdout, _, _, status)
            local index = tonumber(stdout)
            if status == 0 and index and commands[index + 1] then commands[index + 1][3]() end
        end)
end

return gears.table.join(
    awful.key({ "Mod4" }, "#39", ssh, {description = "SSH Manager", group = "app"}),
    awful.key({ "Mod4" }, "#61", palette, {description = "Command palette", group = "app"})
)
