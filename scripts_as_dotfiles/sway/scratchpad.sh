#!/usr/bin/env bash

# Toggle between multiple sway scratchpads
# Usage: scratchpad.sh start|toggle APP_ID WIDTH HEIGHT COMMAND...

action=$1 app_id=$2 width=$3 height=$4
shift 4

on_window() { swaymsg -q "[app_id=\"^$app_id\$\"] $1" 2>/dev/null; }
show="scratchpad show, resize set $width $height, move position center"

start() {
    "$@" &
    for _ in {1..100}; do
        on_window nop && break
        sleep 0.1
    done
    on_window "opacity 0.01, $show"
}

if [ "$action" = start ]; then
    start "$@"
    sleep 1
    on_window "move scratchpad, opacity 1"
else
    swaymsg -q "[floating app_id=\"^(?!$app_id\$).*\.term\$\"] move scratchpad" 2>/dev/null
    if on_window nop; then
        on_window "$show"
    else
        start "$@"
        sleep 0.5
        on_window "opacity 1"
    fi
fi
