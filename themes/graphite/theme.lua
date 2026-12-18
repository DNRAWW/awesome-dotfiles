local gfs = require("gears.filesystem")
local dpi = require("beautiful.xresources").apply_dpi
local theme = dofile(gfs.get_themes_dir() .. "default/theme.lua")

local lavender = "#CAB0DB"
local coral = "#ECA1AA"
theme.wallpaper = os.getenv("HOME") .. "/Pictures/Graphite/purple-horizon.jpg"
theme.background = "#262431"
theme.font = "Noto Sans 10"
theme.bg_normal = "#34313F"
theme.bg_focus = "#494355"
theme.bg_urgent = "#513744"
theme.bg_minimize = theme.bg_normal
theme.bg_systray = theme.bg_normal
theme.fg_normal = "#DBD4DC"
theme.fg_focus = lavender
theme.fg_urgent = coral
theme.fg_minimize = "#ABA2B4"
theme.border_normal = "#514B5D"
theme.border_focus = lavender
theme.border_marked = coral
theme.border_width = dpi(1)
theme.useless_gap = dpi(10)
theme.wibar_height = dpi(34)
theme.panel_spacing = dpi(12)
theme.menu_height = dpi(28)
theme.menu_width = dpi(165)
theme.calendar_theme = "naughty"
theme.clock_format = "%a  %d %b    <b><span foreground='" .. lavender .. "'>%H:%M</span></b>"

theme.taglist_text_font = "DejaVu Sans Mono 11"
theme.taglist_spacing = dpi(12)
theme.taglist_fg_empty = "#A8A0B2"
theme.taglist_fg_occupied = theme.fg_normal
theme.taglist_fg_focus = lavender
theme.taglist_fg_urgent = coral
local numbers, active = {}, {}
for i = 1, 9 do
    numbers[i] = tostring(i)
    active[i] = "<b>[" .. i .. "]</b>"
end
theme.taglist_text_empty = numbers
theme.taglist_text_occupied = numbers
theme.taglist_text_focused = active
theme.taglist_text_urgent = numbers

return theme
