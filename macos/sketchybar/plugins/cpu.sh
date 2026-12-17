#!/usr/bin/env bash
NCPU="$(sysctl -n hw.ncpu)"
PCT="$(ps -A -o %cpu | awk -v n="$NCPU" 'NR>1 {s+=$1} END {val=int(s/n+0.5); if (val>100) val=100; if (val<0) val=0; printf "%d", val}')"
NORM="$(awk -v p="$PCT" 'BEGIN {printf "%.2f", p/100.0}')"

if [ "$PCT" -ge 85 ]; then
    LINE="0xfff87171"; FILL="0x38f87171"
elif [ "$PCT" -ge 70 ]; then
    LINE="0xfffbbf24"; FILL="0x38fbbf24"
else
    LINE="0xffe4e4e7"; FILL="0x30e4e4e7"
fi

/Users/rpcos/.local/bin/sketchybar \
    --push "$NAME" "$NORM" \
    --set "$NAME" graph.color="$LINE" graph.fill_color="$FILL" label="${PCT}%"
