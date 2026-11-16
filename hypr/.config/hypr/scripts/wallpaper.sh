#!/bin/sh
# Wallpaper picker for ~/Wallpapers.
#
#   wallpaper.sh pick      choose any image or video with fuzzel (default)
#   wallpaper.sh restore   re-apply the last choice (run at login)
#   wallpaper.sh list      print what the picker would offer
#
# Images are shown by hyprpaper, videos by mpvpaper. The last choice is kept in
# ~/.local/state/wallpaper/current. greeter.* is skipped: it is the copy used by
# the login screen, not a desktop wallpaper.

DIR="${WALLPAPER_DIR:-$HOME/Wallpapers}"
STATE="${XDG_STATE_HOME:-$HOME/.local/state}/wallpaper"
CONF="$STATE/hyprpaper.conf"

list() {
    find "$DIR" -maxdepth 1 -type f \
        \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \
           -o -iname '*.mp4' -o -iname '*.mkv' -o -iname '*.webm' \) \
        ! -iname 'greeter.*' | sort
}

is_video() {
    case "$1" in
        *.[mM][pP]4 | *.[mM][kK][vV] | *.[wW][eE][bB][mM]) return 0 ;;
    esac
    return 1
}

stop_wallpaper() {
    pkill -x hyprpaper
    pkill -x mpvpaper
    # Wait for the old daemon to release its socket before starting the next one.
    for _ in 1 2 3 4 5 6 7 8 9 10; do
        pgrep -x hyprpaper >/dev/null || pgrep -x mpvpaper >/dev/null || break
        sleep 0.1
    done
}

apply() {
    file=$1
    if [ ! -f "$file" ]; then
        notify-send "Wallpaper" "File not found: $file"
        return 1
    fi
    if is_video "$file" && ! command -v mpvpaper >/dev/null 2>&1; then
        notify-send "Wallpaper" "mpvpaper is not installed, so videos cannot be used"
        return 1
    fi

    mkdir -p "$STATE"
    stop_wallpaper

    if is_video "$file"; then
        setsid mpvpaper -o "no-audio loop hwdec=auto-safe panscan=1.0" ALL "$file" \
            >"$STATE/mpvpaper.log" 2>&1 &
    else
        {
            printf 'splash = false\n\n'
            printf 'wallpaper {\n    monitor =\n    path = %s\n    fit_mode = cover\n}\n' "$file"
        } >"$CONF"
        setsid hyprpaper -c "$CONF" >"$STATE/hyprpaper.log" 2>&1 &
    fi

    printf '%s\n' "$file" >"$STATE/current"
}

pick() {
    choice=$(list | while IFS= read -r f; do basename "$f"; done \
        | fuzzel --dmenu --prompt "wallpaper > " --lines 10 --width 60)
    [ -n "$choice" ] || return 0
    apply "$DIR/$choice" && notify-send "Wallpaper" "$choice"
}

restore() {
    file=$(cat "$STATE/current" 2>/dev/null)
    if [ ! -f "$file" ]; then
        # Nothing saved, or the saved file is gone: fall back to the first image.
        file=$(list | grep -iE '\.(jpe?g|png|webp)$' | head -n 1)
    fi
    [ -n "$file" ] && apply "$file"
}

case "${1:-pick}" in
    pick)    pick ;;
    restore) restore ;;
    list)    list ;;
    *)       echo "usage: $0 [pick|restore|list]" >&2; exit 2 ;;
esac
