#!/usr/bin/env bash
export PATH="/Users/rpcos/.local/bin:/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:$PATH"

SKETCHYBAR="/Users/rpcos/.local/bin/sketchybar"
AEROSPACE="/opt/homebrew/bin/aerospace"

# Map arrangement-ids via AeroSpace NSScreen IDs, excluding tablet virtual displays
IDS="$("$AEROSPACE" list-monitors --format '%{monitor-appkit-nsscreen-screens-id}|%{monitor-name}' 2>/dev/null | awk -F '|' '
    $2 != "SideScreen" && $2 != "GalaxyTabS9" && $1 ~ /^[0-9]+$/ {
        if (out != "") out = out "," $1; else out = $1
    }
    END { print out }
')"

if [ -n "$IDS" ]; then
    "$SKETCHYBAR" --bar display="$IDS"
else
    "$SKETCHYBAR" --bar display=main
fi
