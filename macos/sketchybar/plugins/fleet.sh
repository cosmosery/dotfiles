#!/usr/bin/env bash
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

check_node() {
    local alias="$1"
    local host
    host="$(ssh -G "$alias" 2>/dev/null | awk '/^hostname /{print $2; exit}')"
    if [ -n "$host" ] && nc -zw1 "$host" 22 >/dev/null 2>&1; then
        echo "1" > "$TMP_DIR/$alias"
    else
        echo "0" > "$TMP_DIR/$alias"
    fi
}

check_node home &
check_node dorm &
check_node freerpcos &
wait

UP=0
DOWN_LIST=""
for pair in "home:H" "dorm:D" "freerpcos:P"; do
    alias="${pair%%:*}"
    short="${pair##*:}"
    if [ "$(cat "$TMP_DIR/$alias" 2>/dev/null || echo 0)" = "1" ]; then
        UP="$((UP + 1))"
    else
        DOWN_LIST="${DOWN_LIST:+$DOWN_LIST,}$short"
    fi
done

if [ "$UP" -eq 3 ]; then
    /Users/rpcos/.local/bin/sketchybar --set "$NAME" icon="●" icon.color=0xff4ade80 label="3/3" label.color=0xff71717a
elif [ "$UP" -eq 0 ]; then
    /Users/rpcos/.local/bin/sketchybar --set "$NAME" icon="●" icon.color=0xfff87171 label="0/3" label.color=0xfff87171
else
    /Users/rpcos/.local/bin/sketchybar --set "$NAME" icon="●" icon.color=0xfffbbf24 label="${UP}/3 (-${DOWN_LIST})" label.color=0xfffbbf24
fi
