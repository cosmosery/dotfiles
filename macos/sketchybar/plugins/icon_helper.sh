#!/usr/bin/env bash

source "$HOME/.config/sketchybar/plugins/icon_map.sh"

resolve_app_icon() {
    local app="$1"
    case "$app" in
        "음악") app="Music" ;;
        "캘린더") app="Calendar" ;;
        "시스템 설정") app="System Settings" ;;
        "메모") app="Notes" ;;
        "미리 알림") app="Reminders" ;;
        "미리보기") app="Preview" ;;
        "터미널") app="Terminal" ;;
        "활동 모니터") app="Activity Monitor" ;;
        "파인더") app="Finder" ;;
        "메시지") app="Messages" ;;
        "메일") app="Mail" ;;
        "사진") app="Photos" ;;
        "Token Monitor") app="Activity Monitor" ;;
        "BetterDisplay") app="System Settings" ;;
        "Antigravity") app="Visual Studio Code" ;;
    esac
    __icon_map "$app"
    echo "$icon_result"
}
