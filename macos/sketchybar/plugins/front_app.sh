#!/usr/bin/env bash
export PATH="/Users/rpcos/.local/bin:/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:$PATH"

source "$HOME/.config/sketchybar/plugins/icon_helper.sh"

APP_NAME="${INFO:-}"
if [ -z "$APP_NAME" ]; then
    APP_NAME="$(osascript -e 'tell application "System Events" to get name of first application process whose frontmost is true' 2>/dev/null || true)"
fi

if [ -n "$APP_NAME" ]; then
    GLYPH="$(resolve_app_icon "$APP_NAME")"
    /Users/rpcos/.local/bin/sketchybar --set "$NAME" icon="$GLYPH" label="$APP_NAME"
fi
