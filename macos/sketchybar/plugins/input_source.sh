#!/usr/bin/env bash
SRC="$(/opt/homebrew/bin/im-select 2>/dev/null || true)"
case "$SRC" in
    *Korean*)
        /Users/rpcos/.local/bin/sketchybar --set "$NAME" label="한" label.color=0xfff4f4f5
        ;;
    *)
        /Users/rpcos/.local/bin/sketchybar --set "$NAME" label="EN" label.color=0xffa1a1aa
        ;;
esac
