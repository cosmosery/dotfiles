#!/usr/bin/env bash
if [ "$SENDER" = "volume_change" ] && [ -n "${INFO:-}" ]; then
    VOLUME="$INFO"
else
    VOLUME="$(osascript -e "output volume of (get volume settings)" 2>/dev/null || echo 0)"
fi
MUTED="$(osascript -e "output muted of (get volume settings)" 2>/dev/null || echo false)"

if [ "$MUTED" = "true" ] || [ "${VOLUME:-0}" -eq 0 ]; then
    ICON="󰖁"
    LABEL="Muted"
elif [ "$VOLUME" -ge 60 ]; then
    ICON="󰕾"
    LABEL="${VOLUME}%"
elif [ "$VOLUME" -ge 25 ]; then
    ICON="󰖀"
    LABEL="${VOLUME}%"
else
    ICON="󰕿"
    LABEL="${VOLUME}%"
fi

/Users/rpcos/.local/bin/sketchybar --set "$NAME" icon="$ICON" label="$LABEL"
