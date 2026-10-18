#!/bin/sh
# Power menu for the waybar power button. Picks an action with fuzzel.

choice=$(printf 'lock\nlogout\nsuspend\nreboot\nshutdown\n' \
    | fuzzel --dmenu --prompt "power > " --lines 5 --width 24)

case "$choice" in
    lock)     pidof hyprlock || hyprlock ;;
    logout)   uwsm stop ;;
    suspend)  systemctl suspend ;;
    reboot)   systemctl reboot ;;
    shutdown) systemctl poweroff ;;
esac
