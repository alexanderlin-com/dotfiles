#!/bin/sh
# Color theme switcher: Noct (dark) or Lux (light).
#
#   theme.sh pick      choose a theme with fuzzel (default)
#   theme.sh toggle    switch to the other theme
#   theme.sh noct|lux  switch to that theme
#   theme.sh restore   re-make the links for the last choice (run at login)
#
# The theme files come from the noct-theme repo (./install.sh kitty desktop).
# Each app loads a file named active.*, which this script links to noct.* or
# lux.*, then each running app is told to reload. The links are gitignored.
# The last choice is kept in ~/.local/state/theme/current.
#
# The login screen (SDDM) is not switched here: it is installed system-wide and
# changed by hand.

CONFIG="$HOME/.config"
STATE="${XDG_STATE_HOME:-$HOME/.local/state}/theme"

# One line per link: the folder, then the suffix its theme files share.
# themes/noct.lua becomes the target of themes/active.lua, and so on.
LINKS="
$CONFIG/kitty .conf
$CONFIG/hypr/themes .lua
$CONFIG/hypr/themes .hyprlock.conf
$CONFIG/waybar/themes .css
$CONFIG/fuzzel/themes .ini
$CONFIG/mako/themes .conf
$CONFIG/rmpc/themes .ron
$CONFIG/cava/themes .conf
"

is_theme() {
    case "$1" in
        noct | lux) return 0 ;;
    esac
    return 1
}

current() {
    theme=$(cat "$STATE/current" 2>/dev/null)
    is_theme "$theme" && echo "$theme" || echo noct
}

# Check every file exists before changing anything, so a missing one never
# leaves the desktop half switched.
check() {
    missing=
    while read -r dir suffix; do
        [ -n "$dir" ] || continue
        [ -f "$dir/$1$suffix" ] || missing="$missing $dir/$1$suffix"
    done <<EOF
$LINKS
EOF
    [ -f "$CONFIG/cava/config.base" ] || missing="$missing $CONFIG/cava/config.base"
    if [ -n "$missing" ]; then
        notify-send "Theme" "Missing files, nothing changed:$missing"
        echo "missing:$missing" >&2
        return 1
    fi
}

link() {
    while read -r dir suffix; do
        [ -n "$dir" ] || continue
        # Make the new link beside the old one, then rename it over the top, so
        # an app reading the link never finds it missing.
        ln -sfn "$1$suffix" "$dir/.active$suffix.new" &&
            mv -T "$dir/.active$suffix.new" "$dir/active$suffix"
    done <<EOF
$LINKS
EOF
    # cava 0.10.2 has no include, so its config is written out in full.
    cat "$CONFIG/cava/config.base" "$CONFIG/cava/themes/$1.conf" >"$CONFIG/cava/config.new" &&
        mv "$CONFIG/cava/config.new" "$CONFIG/cava/config"

    mkdir -p "$STATE"
    printf '%s\n' "$1" >"$STATE/current"
}

# Tell each running app to read its colors again. An app that is not running
# picks the theme up when it next starts.
reload() {
    hyprctl reload >/dev/null
    pkill -USR2 -x waybar      # USR2 reloads Waybar's config and style
    makoctl reload 2>/dev/null
    pkill -USR1 -x kitty       # USR1 reloads kitty's config in every window
    pkill -USR1 -x cava        # USR1 reloads cava's config
    if pgrep -x rmpc >/dev/null; then
        rmpc remote set theme "$CONFIG/rmpc/themes/$1.ron" >/dev/null 2>&1
    fi
    # GTK apps, Firefox and the file picker follow this setting.
    case "$1" in
        noct) gsettings set org.gnome.desktop.interface color-scheme prefer-dark ;;
        lux)  gsettings set org.gnome.desktop.interface color-scheme prefer-light ;;
    esac
}

switch() {
    check "$1" || return 1
    link "$1"
    reload "$1"
    notify-send "Theme" "$1"
}

pick() {
    now=$(current)
    choice=$(printf 'noct\nlux\n' | fuzzel --dmenu --prompt "theme ($now) > " --lines 2 --width 30)
    [ -n "$choice" ] || return 0
    switch "$choice"
}

toggle() {
    if [ "$(current)" = noct ]; then switch lux; else switch noct; fi
}

restore() {
    theme=$(current)
    check "$theme" && link "$theme"
}

case "${1:-pick}" in
    pick)       pick ;;
    toggle)     toggle ;;
    noct | lux) switch "$1" ;;
    restore)    restore ;;
    *)          echo "usage: $0 [pick|toggle|noct|lux|restore]" >&2; exit 2 ;;
esac
