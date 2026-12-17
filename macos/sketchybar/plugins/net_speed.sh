#!/usr/bin/env bash
STATE="/tmp/sketchybar-netspeed.state"
IFACE="$(route -n get default 2>/dev/null | awk '/interface:/{print $2}')"
if [ -z "$IFACE" ]; then
    /Users/rpcos/.local/bin/sketchybar --set "$NAME" icon="󰖪" icon.color=0xfff87171 label="Off" label.color=0xfff87171
    exit 0
fi

read -r RX TX <<< "$(netstat -ibn -I "$IFACE" 2>/dev/null | awk 'NR>1 && $7 ~ /^[0-9]+$/ && $10 ~ /^[0-9]+$/ {rx=$7; tx=$10; exit} END {print rx+0, tx+0}')"
NOW="$(date +%s)"

fmt_rate() {
    local bps="$1"
    if [ "$bps" -ge 1048576 ]; then
        awk -v b="$bps" 'BEGIN {printf "%.1fM", b/1048576.0}'
    elif [ "$bps" -ge 1024 ]; then
        printf "%dK" "$((bps / 1024))"
    else
        printf "0K"
    fi
}

RX_BPS=0
TX_BPS=0
if [ -f "$STATE" ]; then
    read -r P_TIME P_IFACE P_RX P_TX < "$STATE" || true
    DT="$((NOW - P_TIME))"
    if [ "$P_IFACE" = "$IFACE" ] && [ "$DT" -gt 0 ] && [ "$RX" -ge "${P_RX:-0}" ] && [ "$TX" -ge "${P_TX:-0}" ]; then
        RX_BPS="$(((RX - P_RX) / DT))"
        TX_BPS="$(((TX - P_TX) / DT))"
    fi
fi
printf "%s %s %s %s\n" "$NOW" "$IFACE" "$RX" "$TX" > "$STATE"

COLOR="0xff71717a"
if [ "$RX_BPS" -ge 524288 ] || [ "$TX_BPS" -ge 524288 ]; then
    COLOR="0xffe4e4e7"
fi

LABEL="↓$(fmt_rate "$RX_BPS") ↑$(fmt_rate "$TX_BPS")"
/Users/rpcos/.local/bin/sketchybar --set "$NAME" icon="󰖩" icon.color=0xff71717a label="$LABEL" label.color="$COLOR"
