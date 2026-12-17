#!/usr/bin/env bash
IP="$(ipconfig getifaddr en0 2>/dev/null || true)"
if [ -n "$IP" ]; then
    ICON="󰖩"
    COLOR="0xff71717a"
    LABEL="$IP"
else
    ICON="󰖪"
    COLOR="0xfff87171"
    LABEL="Off"
fi
/Users/rpcos/.local/bin/sketchybar --set "$NAME" icon="$ICON" icon.color="$COLOR" label="$LABEL"
