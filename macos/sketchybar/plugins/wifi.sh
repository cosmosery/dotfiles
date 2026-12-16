#!/usr/bin/env bash
IP="$(ipconfig getifaddr en0 2>/dev/null || true)"
if [ -n "$IP" ]; then
    LABEL="$IP"
    ICON="󰖩"
    COLOR="0xff88c0d0"
else
    ICON="󰖪"
    LABEL="Off"
    COLOR="0xffbf616a"
fi
/Users/rpcos/.local/bin/sketchybar --set "$NAME" icon="$ICON" icon.color="$COLOR" label="$LABEL"
