#!/usr/bin/env bash
BATT_INFO="$(pmset -g batt)"
PERCENTAGE="$(printf '%s\n' "$BATT_INFO" | grep -Eo "\d+%" | head -n 1 | cut -d% -f1)"
CHARGING="$(printf '%s\n' "$BATT_INFO" | grep -E "AC Power|charging" || true)"

[ -z "$PERCENTAGE" ] && exit 0

if [ -n "$CHARGING" ]; then
    ICON="󰂄"
    COLOR="0xff4ade80"
elif [ "$PERCENTAGE" -ge 80 ]; then
    ICON="󰁹"
    COLOR="0xffd4d4d8"
elif [ "$PERCENTAGE" -ge 50 ]; then
    ICON="󰁾"
    COLOR="0xffd4d4d8"
elif [ "$PERCENTAGE" -ge 20 ]; then
    ICON="󰁻"
    COLOR="0xfffbbf24"
else
    ICON="󰂃"
    COLOR="0xfff87171"
fi

/Users/rpcos/.local/bin/sketchybar --set "$NAME" icon="$ICON" icon.color="$COLOR" label="${PERCENTAGE}%"
