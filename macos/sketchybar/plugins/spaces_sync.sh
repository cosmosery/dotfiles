#!/usr/bin/env bash
export PATH="/Users/rpcos/.local/bin:/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:$PATH"

source "$HOME/.config/sketchybar/plugins/icon_helper.sh"

AEROSPACE="/opt/homebrew/bin/aerospace"
SKETCHYBAR="/Users/rpcos/.local/bin/sketchybar"

FOCUSED="${FOCUSED_WORKSPACE:-$($AEROSPACE list-workspaces --focused 2>/dev/null || true)}"
VISIBLE_LIST="$($AEROSPACE list-workspaces --monitor all --visible 2>/dev/null || true)"
WINDOWS_JSON="$($AEROSPACE list-windows --all --format '%{workspace} %{app-name}' --json 2>/dev/null || echo "[]")"

CMD_ARGS=()

for sid in 1 2 3 4 5 6 7 8 9; do
    apps=$(printf '%s' "$WINDOWS_JSON" | /opt/homebrew/bin/jq -r --arg ws "$sid" '
        [.[] | select(.workspace == $ws) | .["app-name"]] | unique | .[]
    ' 2>/dev/null || true)

    icon_strip=""
    if [ -n "$apps" ]; then
        while IFS= read -r app; do
            [ -z "$app" ] && continue
            glyph="$(resolve_app_icon "$app")"
            if [ -n "$icon_strip" ]; then
                icon_strip="$icon_strip $glyph"
            else
                icon_strip="$glyph"
            fi
        done <<< "$apps"
    fi

    is_visible=0
    if printf '%s\n' "$VISIBLE_LIST" | grep -qx "$sid"; then
        is_visible=1
    fi

    if [ "$sid" = "$FOCUSED" ]; then
        CMD_ARGS+=(
            --set "space.$sid"
            drawing=on
            background.color=0x26ffffff
            background.border_color=0x44ffffff
            icon.color=0xffffffff
            label.color=0xffffffff
            label="$icon_strip"
            label.drawing="$( [ -n "$icon_strip" ] && echo on || echo off )"
            icon.padding_right="$( [ -n "$icon_strip" ] && echo 5 || echo 7 )"
        )
    elif [ "$is_visible" -eq 1 ]; then
        CMD_ARGS+=(
            --set "space.$sid"
            drawing=on
            background.color=0x14ffffff
            background.border_color=0x22ffffff
            icon.color=0xffe4e4e7
            label.color=0xffd4d4d8
            label="$icon_strip"
            label.drawing="$( [ -n "$icon_strip" ] && echo on || echo off )"
            icon.padding_right="$( [ -n "$icon_strip" ] && echo 5 || echo 7 )"
        )
    elif [ -n "$icon_strip" ]; then
        CMD_ARGS+=(
            --set "space.$sid"
            drawing=on
            background.color=0x00000000
            background.border_color=0x00000000
            icon.color=0xff71717a
            label.color=0xffa1a1aa
            label="$icon_strip"
            label.drawing=on
            icon.padding_right=5
        )
    else
        CMD_ARGS+=(
            --set "space.$sid"
            drawing=off
        )
    fi
done

"$SKETCHYBAR" "${CMD_ARGS[@]}"

# Smart focus border: show only when focused workspace has 2+ windows
if [ -x "/Users/rpcos/.local/bin/borders" ] && [ -n "$FOCUSED" ]; then
    WIN_COUNT=$(printf '%s' "$WINDOWS_JSON" | /opt/homebrew/bin/jq --arg ws "$FOCUSED" '[.[] | select(.workspace == $ws)] | length' 2>/dev/null || echo 0)
    if [ "${WIN_COUNT:-0}" -ge 2 ]; then
        /Users/rpcos/.local/bin/borders active_color=0xff88c0d0 >/dev/null 2>&1 || true
    else
        /Users/rpcos/.local/bin/borders active_color=0x00000000 >/dev/null 2>&1 || true
    fi
fi
