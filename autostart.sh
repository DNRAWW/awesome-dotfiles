#!/bin/sh

export XDG_CURRENT_DESKTOP=awesome
export GTK_THEME=Adwaita-dark

dbus-update-activation-environment --systemd \
    DISPLAY XAUTHORITY XDG_CURRENT_DESKTOP GTK_THEME &&
    systemctl --user restart xdg-desktop-portal-gtk.service xdg-desktop-portal.service

setxkbmap -layout us,ru -option grp:win_space_toggle
xrandr --output DP-0 --primary --mode 2560x1440 --rate 165 \
       --output HDMI-0 --mode 1920x1080 --rate 120 --above DP-0
