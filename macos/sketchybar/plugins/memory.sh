#!/usr/bin/env bash
FREE_PCT="$(memory_pressure -Q 2>/dev/null | awk '/System-wide memory free percentage:/ {gsub(/%/, "", $NF); print $NF}')"
LEVEL="$(sysctl -n kern.memorystatus_vm_pressure_level 2>/dev/null || echo 1)"

[ -z "$FREE_PCT" ] && exit 0
PRESSURE="$((100 - FREE_PCT))"

if [ "$LEVEL" -ge 4 ] || [ "$PRESSURE" -ge 85 ]; then
    COLOR="0xfff87171"
elif [ "$LEVEL" -ge 2 ] || [ "$PRESSURE" -ge 70 ]; then
    COLOR="0xfffbbf24"
else
    COLOR="0xff71717a"
fi

/Users/rpcos/.local/bin/sketchybar --set "$NAME" icon.color="$COLOR" label="${PRESSURE}%"
