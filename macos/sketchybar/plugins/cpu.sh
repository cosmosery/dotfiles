#!/usr/bin/env bash
NCPU="$(sysctl -n hw.ncpu)"
USAGE="$(ps -A -o %cpu | awk -v n="$NCPU" 'NR>1 {s+=$1} END {val=int(s/n+0.5); if (val>100) val=100; printf "%d%%", val}')"
/Users/rpcos/.local/bin/sketchybar --set "$NAME" label="$USAGE"
