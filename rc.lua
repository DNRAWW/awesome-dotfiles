-- If LuaRocks is installed, make sure that packages installed through it are
-- found (e.g. lgi). If LuaRocks is not installed, do nothing.
pcall(require, "luarocks.loader")

-- Standard awesome library
local gears = require("gears")
local awful = require("awful")
require("awful.autofocus")
-- Widget and layout library
local wibox = require("wibox")
-- Theme handling library
local beautiful = require("beautiful")
-- Notification library
local naughty = require("naughty")
local menubar = require("menubar")
local workspace_icons = require("workspace_icons")
local hotkeys_popup = require("awful.hotkeys_popup")
local calendar_widget = require("awesome-wm-widgets.calendar-widget.calendar")
--local runonce = require("runonce")
-- Enable hotkeys help widget for VIM and other apps
-- when client with a matching name is opened:
require("awful.hotkeys_popup.keys")

-- {{{ Error handling
-- Check if awesome encountered an error during startup and fell back to
-- another config (This code will only ever execute for the fallback config)
if awesome.startup_errors then
    naughty.notify({ preset = naughty.config.presets.critical,
                     title = "Oops, there were errors during startup!",
                     text = awesome.startup_errors })
end

-- Handle runtime errors after startup
do
    local in_error = false
    awesome.connect_signal("debug::error", function (err)
        -- Make sure we don't go into an endless error loop
        if in_error then return end
        in_error = true

        naughty.notify({ preset = naughty.config.presets.critical,
                         title = "Oops, an error happened!",
                         text = tostring(err) })
        in_error = false
    end)
end
-- }}}

-- {{{ Variable definitions
-- Themes define colours, icons, font and wallpapers.
beautiful.init(gears.filesystem.get_configuration_dir() .. "themes/graphite/theme.lua")

-- This is used later as the default terminal and editor to run.
terminal = "kitty"
editor = "emacsclient -c" -- os.getenv("EDITOR") or "nano"
editor_cmd = "kitty -e emacsclient -t"

-- Default modkey.
-- Usually, Mod4 is the key with a logo between Control and Alt.
-- If you do not like this or do not have such a key,
-- I suggest you to remap Mod4 to another key using xmodmap or other tools.
-- However, you can use another modifier like Mod1, but it may interact with others.
modkey = "Mod4"

-- Notification appearance and size limits
require("notifications")

-- Dwindle layout whose first split follows the tag's master width factor,
-- so Mod+h/l can resize it. The stock dwindle always splits 50/50.
local dwindle = { name = "dwindle" }
function dwindle.arrange(p)
  local wa = p.workarea
  local cls = p.clients
  local n = #cls
  local t = screen[p.screen].selected_tag
  local mwfact = t and t.master_width_factor or 0.5
  local x, y, w, h = wa.x, wa.y, wa.width, wa.height

  for k, c in ipairs(cls) do
    local g = { x = x, y = y, width = w, height = h }
    if k < n then
      if k % 2 == 1 then
        g.width = math.floor(w * (k == 1 and mwfact or 0.5))
        x, w = x + g.width, w - g.width
      else
        g.height = math.floor(h / 2)
        y, h = y + g.height, h - g.height
      end
    end
    p.geometries[c] = g
  end
end

-- Table of layouts to cover with awful.layout.inc, order matters.
awful.layout.layouts = {
    dwindle,
}
-- }}}

-- {{{ Menu
-- Create a launcher widget and a main menu
myawesomemenu = {
   { "hotkeys", function() hotkeys_popup.show_help(nil, awful.screen.focused()) end },
   { "manual", terminal .. " -e man awesome" },
   { "edit config", editor_cmd .. " " .. awesome.conffile },
   { "restart", awesome.restart },
   { "quit", function() awesome.quit() end },
}

mymainmenu = awful.menu({ items = { { "awesome", myawesomemenu, beautiful.awesome_icon },
                                    { "open terminal", terminal }
                                  }
                        })

-- Menubar configuration
menubar.utils.terminal = terminal -- Set the terminal for applications that require it
-- }}}

-- Keyboard map indicator and switcher
mykeyboardlayout = awful.widget.keyboardlayout()

-- {{{ Wibar
-- Create a textclock widget
mytextclock = wibox.widget.textclock(beautiful.clock_format)

-- default
-- local cw = calendar_widget()
-- or customized
local cw = calendar_widget({
    theme = beautiful.calendar_theme or "nord",
    placement = 'top_center',
    start_sunday = false,
    radius = 8,
-- with customized next/previous (see table above)
--    previous_month_button = 1,
--    next_month_button = 3,
})
mytextclock:connect_signal("button::press",
    function(_, _, _, button)
        if button == 1 then cw.toggle() end
    end)

-- Tray menu
tray = wibox.widget.systray()
tray.visible = false

local tasklist_buttons = gears.table.join(
                     awful.button({ }, 1, function (c)
                                              if c == client.focus then
                                                  c.minimized = true
                                              else
                                                  c:emit_signal(
                                                      "request::activate",
                                                      "tasklist",
                                                      {raise = true}
                                                  )
                                              end
                                          end),
                     awful.button({ }, 3, function()
                                              awful.menu.client_list({ theme = { width = 250 } })
                                          end),
                     awful.button({ }, 4, function ()
                                              awful.client.focus.byidx(1)
                                          end),
                     awful.button({ }, 5, function ()
                                              awful.client.focus.byidx(-1)
                                          end))

local function set_wallpaper(s)
    -- Wallpaper
    if beautiful.wallpaper then
      local wallpaper =  beautiful.wallpaper
        -- If wallpaper is a function, call it with the screen
        if type(wallpaper) == "function" then
            wallpaper = wallpaper(s)
        end
        gears.wallpaper.maximized(wallpaper, s)
    elseif beautiful.background then
        gears.wallpaper.set(beautiful.background)
    end
end



-- Re-set wallpaper when a screen's geometry changes (e.g. different resolution)
screen.connect_signal("property::geometry", set_wallpaper)

local logout_menu_widget = require("awesome-wm-widgets.logout-menu-widget.logout-menu")
local volume_widget = require('awesome-wm-widgets.pactl-widget.volume')
local setup_panel = require("panel")
local cpu_widget = require("awesome-wm-widgets.cpu-widget.cpu-widget")

awful.screen.connect_for_each_screen(function(s)
    -- Wallpaper
    set_wallpaper(s)


    -- Each screen has its own tag table.
    awful.tag({ "1", "2", "3", "4", "5", "6", "7", "8", "9" }, s, awful.layout.layouts[1])

    -- Create a promptbox for each screen
    s.mypromptbox = awful.widget.prompt()
    -- Create an imagebox widget which will contain an icon indicating which layout we're using.
    -- We need one layoutbox per screen.
    s.mylayoutbox = awful.widget.layoutbox(s)
    s.mylayoutbox:buttons(gears.table.join(
                           awful.button({ }, 1, function () awful.layout.inc( 1) end),
                           awful.button({ }, 3, function () awful.layout.inc(-1) end),
                           awful.button({ }, 4, function () awful.layout.inc( 1) end),
                           awful.button({ }, 5, function () awful.layout.inc(-1) end)))
    s.mytaglist = workspace_icons(s, modkey)

    -- Create a tasklist widget
    s.mytasklist = awful.widget.tasklist {
        screen  = s,
        filter  = awful.widget.tasklist.filter.focused,

        widget_template = {
          -- {
          --  wibox.widget.base.make_widget(),
          --  forced_height = 5,
          --  id            = 'background_role',
          --  widget        = wibox.container.background,
          --},
          {
            {
                id     = 'clienticon',
                widget = awful.widget.clienticon,
            },
            margins = 5,
            widget  = wibox.container.margin
          },
          nil,
          layout = wibox.layout.align.vertical,
        },
        -- buttons = tasklist_buttons
    }

    -- Create the wibox
    s.mywibox = awful.wibar({ position = "top", screen = s, height = beautiful.wibar_height, bg = beautiful.bg_normal })

    s.systray = wibox.widget.systray()
    s.systray.visible = false

    setup_panel(s, mytextclock, mykeyboardlayout,
        cpu_widget({ color = beautiful.fg_focus }), volume_widget(), logout_menu_widget())
end)
-- }}}

-- {{{ Mouse bindings
root.buttons(gears.table.join(
    awful.button({ }, 3, function () mymainmenu:toggle() end),
    awful.button({ }, 4, awful.tag.viewnext),
    awful.button({ }, 5, awful.tag.viewprev)
))
-- }}}

activetags = {}

-- {{{ Key bindings
local scratchpad = require("scratchpad")
globalkeys = gears.table.join(

-- Custom keybindings
    scratchpad.key,
    require("keepass"),
    require("palette"),
    awful.key({ modkey }, "#40", function()
        awful.spawn({ os.getenv("HOME") .. "/.local/bin/rofi-docker" }, false)
    end, {description = "Docker containers", group = "app"}),
    awful.key({ modkey, "Shift" }, "p", function () awful.spawn.with_shell("~/.config/awesome/power_menu.sh") end,
              {description = "Power menu", group = "utility"}),
    awful.key({ modkey,           }, "p", function () awful.spawn("rofi -show drun -display-drun '❯'") end,
       {description = "show rofi", group = "app"}),
    awful.key({ modkey, "Shift"}, ";", function () awful.spawn("splatmoji type") end,
      {description = "rofimoji", group = "app"}),
    awful.key({ modkey,           }, "b", function () awful.spawn("firefox") end,
       {description = "open firefox", group = "app"}),
    awful.key({ modkey,           }, "e", function () awful.spawn("emacsclient -c") end,
       {description = "Open emacs client", group = "app"}),
    awful.key({ modkey, "Shift"}, "t", function()  awful.screen.focused().systray.visible = not awful.screen.focused().systray.visible
                                       end, {description = "Toggle systray visibility", group = "custom"}),
    awful.key({ modkey}, "0",
      function()
        local activetags = _ENV.activetags
        local s = awful.screen.focused()
        local h = require('helpers')
        if activetags[s] == nil then
          activetags[s] = h.copy(s.selected_tags)
          awful.tag.viewmore(s.tags, s)
        else
          awful.tag.viewnone(s)
          for _,tag in ipairs(activetags[s]) do
            tag.selected = true
          end
          activetags[s] = nil
        end
      end,
      {description = "Toggle all tags visibility", group = "custom"}
    ),

-- Screenshot
    awful.key({  }, "Print", function () awful.spawn("flameshot full -c") end,
              {description = "fullscreen screenshot", group = "screenshot"}),
    awful.key({ modkey, "Shift" }, "s", function () awful.spawn("flameshot gui --clipboard --accept-on-select") end,
              {description = "selection screenshot", group = "screenshot"}),

-- Media
    awful.key({ }, "XF86AudioRaiseVolume", function () awful.util.spawn("pactl set-sink-volume 0 +5%", false) end),
    awful.key({ }, "XF86AudioLowerVolume", function () awful.util.spawn("pactl set-sink-volume 0 -5%", false) end),
    awful.key({ }, "XF86AudioMute", function () awful.util.spawn("pactl set-sink-mute 0 toggle", false) end),
    awful.key({ }, "XF86AudioPlay", function () awful.util.spawn("playerctl play-pause", false) end),
    awful.key({ }, "XF86AudioPause", function () awful.util.spawn("playerctl play-pause", false) end),
    awful.key({ }, "XF86AudioStop", function () awful.util.spawn("playerctl stop", false) end),
    awful.key({ }, "XF86AudioNext", function () awful.util.spawn("playerctl next", false) end),
    awful.key({ }, "XF86AudioPrev", function () awful.util.spawn("playerctl previous", false) end),

    awful.key({ modkey }, "space", function ()
        mykeyboardlayout.next_layout()
        naughty.notify({
            icon = gears.filesystem.get_configuration_dir().."assets/kbd.svg",
            text = string.upper(
              mykeyboardlayout._layout[(
                mykeyboardlayout._current + 1)
                  % #mykeyboardlayout._layout
                  +1]) })
                                          end,
      {description = "Change keyboard layout", group = "utility"}),

-- Space as second ctrl toggle
    awful.key({}, "Pause", function() awful.spawn.with_shell("~/scripts/xcs") end),
    
-- Default keybingings

    -- Unused, super s is used by spotify
    --awful.key({ modkey,           }, "s",      hotkeys_popup.show_help,
    --          {description="show help", group="awesome"}),
    awful.key({ modkey,           }, "Left",   awful.tag.viewprev,
              {description = "view previous", group = "tag"}),
    awful.key({ modkey,           }, "Right",  awful.tag.viewnext,
              {description = "view next", group = "tag"}),
    awful.key({ modkey,           }, "Escape", awful.tag.history.restore,
              {description = "go back", group = "tag"}),

    awful.key({ modkey,           }, "j",
        function ()
            awful.client.focus.byidx( 1)
        end,
        {description = "focus next by index", group = "client"}
    ),
    awful.key({ modkey,           }, "k",
        function ()
            awful.client.focus.byidx(-1)
        end,
        {description = "focus previous by index", group = "client"}
    ),
    awful.key({ modkey,           }, "w", function () mymainmenu:show() end,
              {description = "show main menu", group = "awesome"}),

    -- Layout manipulation
    awful.key({ modkey, "Shift"   }, "j", function () awful.client.swap.byidx(  1)    end,
              {description = "swap with next client by index", group = "client"}),
    awful.key({ modkey, "Shift"   }, "k", function () awful.client.swap.byidx( -1)    end,
              {description = "swap with previous client by index", group = "client"}),
    awful.key({ modkey, "Control" }, "j", function () awful.screen.focus_relative( 1) end,
              {description = "focus the next screen", group = "screen"}),
    awful.key({ modkey, "Control" }, "k", function () awful.screen.focus_relative(-1) end,
              {description = "focus the previous screen", group = "screen"}),
    awful.key({ modkey,           }, "u", awful.client.urgent.jumpto,
              {description = "jump to urgent client", group = "client"}),
    awful.key({ modkey,           }, "Tab",
        function ()
            awful.client.focus.history.previous()
            if client.focus then
                client.focus:raise()
            end
        end,
        {description = "go back", group = "client"}),

    -- Standard program
    awful.key({ modkey,           }, "Return", function () awful.spawn(terminal) end,
              {description = "open a terminal", group = "launcher"}),
    awful.key({ modkey, "Shift" }, "r",
      function()
        local file = io.open(gears.filesystem.get_configuration_dir() .. "reload.lck", "w")
        file:write("reloading awesome...")
        file:close()

        awesome.restart()
      end,
              {description = "reload awesome", group = "awesome"}),
    awful.key({ modkey, "Shift"   }, "e", awesome.quit,
              {description = "quit awesome", group = "awesome"}),

    awful.key({ modkey,           }, "l",     function () awful.tag.incmwfact( 0.05)          end,
              {description = "increase master width factor", group = "layout"}),
    awful.key({ modkey,           }, "h",     function () awful.tag.incmwfact(-0.05)          end,
              {description = "decrease master width factor", group = "layout"}),
    awful.key({ modkey, "Shift"   }, "h",     function () awful.tag.incnmaster( 1, nil, true) end,
              {description = "increase the number of master clients", group = "layout"}),
    awful.key({ modkey, "Shift"   }, "l",     function () awful.tag.incnmaster(-1, nil, true) end,
              {description = "decrease the number of master clients", group = "layout"}),
    awful.key({ modkey, "Control" }, "h",     function () awful.tag.incncol( 1, nil, true)    end,
              {description = "increase the number of columns", group = "layout"}),
    awful.key({ modkey, "Control" }, "l",     function () awful.tag.incncol(-1, nil, true)    end,
              {description = "decrease the number of columns", group = "layout"}),
    -- awful.key({ modkey, "Shift"     }, "space", function () awful.layout.inc( 1)                end,
    --          {description = "select next", group = "layout"}),
    --Pretty useless with few layouts
    --awful.key({ modkey, "Shift"   }, "space", function () awful.layout.inc(-1)                end,
    --          {description = "select previous", group = "layout"}),

    awful.key({ modkey, "Control" }, "n",
              function ()
                  local c = awful.client.restore()
                  -- Focus restored client
                  if c then
                    c:emit_signal(
                        "request::activate", "key.unminimize", {raise = true}
                    )
                  end
              end,
              {description = "restore minimized", group = "client"}),

    -- Prompt
    awful.key({ modkey },            "r",     function () awful.screen.focused().mypromptbox:run() end,
              {description = "run prompt", group = "launcher"}),

    awful.key({ modkey }, "x",
              function ()
                  awful.prompt.run {
                    prompt       = "Run Lua code: ",
                    textbox      = awful.screen.focused().mypromptbox.widget,
                    exe_callback = awful.util.eval,
                    history_path = awful.util.get_cache_dir() .. "/history_eval"
                  }
              end,
              {description = "lua execute prompt", group = "awesome"})
    -- Menubar
    -- awful.key({ modkey }, "p", function() menubar.show() end,
    --           {description = "show the menubar", group = "launcher"})
)

clientkeys = gears.table.join(
    awful.key({ modkey,           }, "f",
        function (c)
            c.fullscreen = not c.fullscreen
            c:raise()
        end,
        {description = "toggle fullscreen", group = "client"}),
    awful.key({ modkey, "Shift"   }, "q",      function (c) c:kill()                         end,
              {description = "close", group = "client"}),
    awful.key({ modkey, "Control" }, "space",  awful.client.floating.toggle                     ,
              {description = "toggle floating", group = "client"}),
    awful.key({ modkey, "Control" }, "Return", function (c) c:swap(awful.client.getmaster()) end,
              {description = "move to master", group = "client"}),
    awful.key({ modkey,           }, "o",      function (c) c:move_to_screen()               end,
              {description = "move to screen", group = "client"}),
    awful.key({ modkey,  "Control" }, "t",      function (c) c.ontop = not c.ontop            end,
              {description = "toggle keep on top", group = "client"}),
    awful.key({ modkey,           }, "n",
        function (c)
            -- The client currently has the input focus, so it cannot be
            -- minimized, since minimized clients can't have the focus.
            c.minimized = true
        end ,
        {description = "minimize", group = "client"}),
    awful.key({ modkey,           }, "m",
        function (c)
            c.maximized = not c.maximized
            c:raise()
        end ,
        {description = "(un)maximize", group = "client"}),
    awful.key({ modkey, "Control" }, "m",
        function (c)
            c.maximized_vertical = not c.maximized_vertical
            c:raise()
        end ,
        {description = "(un)maximize vertically", group = "client"}),
    awful.key({ modkey, "Shift"   }, "m",
        function (c)
            c.maximized_horizontal = not c.maximized_horizontal
            c:raise()
        end ,
        {description = "(un)maximize horizontally", group = "client"}),

    -- Resize floating clients
    awful.key({ modkey, "Mod1" }, "l", function (c) c:relative_move(0, 0,  20,   0) end,
              {description = "grow width", group = "client"}),
    awful.key({ modkey, "Mod1" }, "h", function (c) c:relative_move(0, 0, -20,   0) end,
              {description = "shrink width", group = "client"}),
    awful.key({ modkey, "Mod1" }, "j", function (c) c:relative_move(0, 0,   0,  20) end,
              {description = "grow height", group = "client"}),
    awful.key({ modkey, "Mod1" }, "k", function (c) c:relative_move(0, 0,   0, -20) end,
              {description = "shrink height", group = "client"})
)

-- Bind all key numbers to tags.
-- Be careful: we use keycodes to make it work on any keyboard layout.
-- This should map on the top row of your keyboard, usually 1 to 9.
for i = 1, 9 do
    globalkeys = gears.table.join(globalkeys,
        -- View tag only.
        awful.key({ modkey }, "#" .. i + 9,
                  function ()
                        local screen = awful.screen.focused()
                        local tag = screen.tags[i]
                        if tag then
                           tag:view_only()
                        end
                  end,
                  {description = "view tag #"..i, group = "tag"}),
        -- Toggle tag display.
        awful.key({ modkey, "Control" }, "#" .. i + 9,
                  function ()
                      local screen = awful.screen.focused()
                      local tag = screen.tags[i]
                      if tag then
                         awful.tag.viewtoggle(tag)
                      end
                  end,
                  {description = "toggle tag #" .. i, group = "tag"}),
        -- Move client to tag.
        awful.key({ modkey, "Shift" }, "#" .. i + 9,
                  function ()
                      if client.focus then
                          local tag = client.focus.screen.tags[i]
                          if tag then
                              client.focus:move_to_tag(tag)
                          end
                     end
                  end,
                  {description = "move focused client to tag #"..i, group = "tag"}),
        -- Toggle tag on focused client.
        awful.key({ modkey, "Control", "Shift" }, "#" .. i + 9,
                  function ()
                      if client.focus then
                          local tag = client.focus.screen.tags[i]
                          if tag then
                              client.focus:toggle_tag(tag)
                          end
                      end
                  end,
                  {description = "toggle focused client on tag #" .. i, group = "tag"})
    )
end

clientbuttons = gears.table.join(
    awful.button({ }, 1, function (c)
        c:emit_signal("request::activate", "mouse_click", {raise = true})
    end),
    awful.button({ modkey }, 1, function (c)
        c:emit_signal("request::activate", "mouse_click", {raise = true})
        awful.mouse.client.move(c)
    end),
    awful.button({ modkey }, 3, function (c)
        c:emit_signal("request::activate", "mouse_click", {raise = true})
        awful.mouse.client.resize(c)
    end)
)

-- Set keys
root.keys(globalkeys)
-- }}}

-- {{{ Rules
-- Rules to apply to new clients (through the "manage" signal).
awful.rules.rules = {
    -- All clients will match this rule.
    { rule = { },
      properties = { border_width = beautiful.border_width,
                     border_color = beautiful.border_normal,
                     focus = awful.client.focus.filter,
                     raise = true,
                     keys = clientkeys,
                     buttons = clientbuttons,
                     screen = awful.screen.preferred,
                     placement = awful.placement.no_overlap+awful.placement.no_offscreen
     }
    },

    -- Floating clients.
    { rule_any = {
        instance = {
          "DTA",  -- Firefox addon DownThemAll.
          "copyq",  -- Includes session name in class.
          "pinentry",
          "origin.exe", -- Origin client
        },
        class = {
          "Arandr",
          "Blueman-manager",
          "Gpick",
          "Kruler",
          "MessageWin",  -- kalarm.
          "Sxiv",
          "Tor Browser", -- Needs a fixed window size to avoid fingerprinting by screen size.
          "Wpa_gui",
          "veromix",
          "xtightvncviewer"},

        -- Note that the name property shown in xprop might be set slightly after creation of the client
        -- and the name shown there might not match defined rules here.
        name = {
          "Event Tester",  -- xev.
        },
        role = {
          "AlarmWindow",  -- Thunderbird's calendar.
          "ConfigManager",  -- Thunderbird's about:config.
          "pop-up",       -- e.g. Google Chrome's (detached) Developer Tools.
        }
      }, properties = { floating = true }},

    scratchpad.rule,

    -- Add titlebars to normal clients and dialogs
    { rule_any = {type = { "normal", "dialog" }
      }, properties = { titlebars_enabled = false }
    },


}
-- }}}

-- {{{ Signals
-- Signal function to execute when a new client appears.
client.connect_signal("manage", function (c)
    -- Set the windows at the slave,
    -- i.e. put it at the end of others instead of setting it master.
    -- if not awesome.startup then awful.client.setslave(c) end

    if awesome.startup
      and not c.size_hints.user_position
      and not c.size_hints.program_position then
        -- Prevent clients from being unreachable after screen count changes.
        awful.placement.no_offscreen(c)
    end
end)

-- Add a titlebar if titlebars_enabled is set to true in the rules.
client.connect_signal("request::titlebars", function(c)
    -- buttons for the titlebar
    local buttons = gears.table.join(
        awful.button({ }, 1, function()
            c:emit_signal("request::activate", "titlebar", {raise = true})
            awful.mouse.client.move(c)
        end),
        awful.button({ }, 3, function()
            c:emit_signal("request::activate", "titlebar", {raise = true})
            awful.mouse.client.resize(c)
        end)
    )

    awful.titlebar(c) : setup {
        { -- Left
            awful.titlebar.widget.iconwidget(c),
            buttons = buttons,
            layout  = wibox.layout.fixed.horizontal
        },
        { -- Middle
            { -- Title
                align  = "center",
                widget = awful.titlebar.widget.titlewidget(c)
            },
            buttons = buttons,
            layout  = wibox.layout.flex.horizontal
        },
        { -- Right
            awful.titlebar.widget.floatingbutton (c),
            awful.titlebar.widget.maximizedbutton(c),
            awful.titlebar.widget.stickybutton   (c),
            awful.titlebar.widget.ontopbutton    (c),
            awful.titlebar.widget.closebutton    (c),
            layout = wibox.layout.fixed.horizontal()
        },
        layout = wibox.layout.align.horizontal
    }
end)

-- Enable sloppy focus, so that focus follows mouse.
client.connect_signal("mouse::enter", function(c)
    c:emit_signal("request::activate", "mouse_enter", {raise = false})
end)

client.connect_signal("focus", function(c) c.border_color = beautiful.border_focus or beautiful.border_normal end)
client.connect_signal("unfocus", function(c) c.border_color = beautiful.border_normal end)
-- }}}

-- Custom commands

-- naughty.notify({title = "theme color for bar:", text = beautiful.tasklist_bg_normal})

-- Wait for xrandr in autostart.sh before resolving output names.
local start_workspaces = require("workspaces")
local setup = gears.filesystem.get_configuration_dir() .. "autostart.sh"
local pid = awful.spawn.easy_async({ setup }, function(_, stderr, _, code)
    if code ~= 0 then gears.debug.print_warning(stderr) end
    gears.timer.delayed_call(start_workspaces)
end)
if type(pid) ~= "number" then
    gears.debug.print_warning(tostring(pid))
    gears.timer.delayed_call(start_workspaces)
end
