#!/usr/bin/env bash
[ -n "$TMUX" ] || { echo "not inside tmux"; exit 1; }
tmux split-window -h -d -t "$TMUX_PANE" -c "$PWD" mdfried --watch "$1"
