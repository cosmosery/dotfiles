#!/usr/bin/env bash
FREE_PCT="$(memory_pressure -Q 2>/dev/null | awk '/System-wide memory free percentage:/ {gsub(/%/, "", $NF); print $NF}')"
LEVEL="$(sysctl -n kern.memorystatus_vm_pressure_level 2>/dev/null || echo 1)"

[ -z "$FREE_PCT" ] && exit 0
PRESSURE="$((100 - FREE_PCT))"
NORM="$(awk -v p="$PRESSURE" 'BEGIN {printf "%.2f", p/100.0}')"

if [ "$LEVEL" -ge 4 ] || [ "$PRESSURE" -ge 85 ]; then
    LINE="0xfff87171"; FILL="0x38f87171"
elif [ "$LEVEL" -ge 2 ] || [ "$PRESSURE" -ge 70 ]; then
    LINE="0xfffbbf24"; FILL="0x38fbbf24"
else
    LINE="0xffa1a1aa"; FILL="0x30a1a1aa"
fi

/Users/rpcos/.local/bin/sketchybar \
    --push "$NAME" "$NORM" \
    --set "$NAME" graph.color="$LINE" graph.fill_color="$FILL" icon.color="$LINE" label="${PRESSURE}%"
