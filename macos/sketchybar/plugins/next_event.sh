#!/usr/bin/env bash
/usr/bin/python3 - << 'PYEOF'
import datetime, os, sqlite3, subprocess, time
from pathlib import Path

SKETCHYBAR = "/Users/rpcos/.local/bin/sketchybar"
NAME = os.environ.get("NAME", "next_event")
DB = Path.home() / "Library/Group Containers/group.com.apple.calendar/Calendar.sqlitedb"
APPLE_EPOCH = 978307200

def set_item(drawing="off", icon="󰃭", icon_color="0xff71717a", label="", label_color="0xffa1a1aa"):
    cmd = [
        SKETCHYBAR, "--set", NAME,
        f"drawing={drawing}",
        f"icon={icon}",
        f"icon.color={icon_color}",
        f"label={label}",
        f"label.color={label_color}",
    ]
    subprocess.run(cmd, check=False)

if not DB.exists():
    set_item(drawing="off")
    raise SystemExit(0)

now_ts = time.time()
now_apple = now_ts - APPLE_EPOCH
end_apple = now_apple + 3 * 86400

try:
    con = sqlite3.connect(f"file:{DB}?mode=ro", uri=True, timeout=1.0)
    rows = con.execute("""
        SELECT oc.occurrence_date, oc.occurrence_end_date, ci.summary, ci.all_day
        FROM OccurrenceCache oc
        JOIN CalendarItem ci ON oc.event_id = ci.ROWID
        WHERE oc.occurrence_end_date >= ? AND oc.occurrence_date <= ?
          AND ci.summary IS NOT NULL AND trim(ci.summary) != ''
        ORDER BY ci.all_day ASC, oc.occurrence_date ASC
        LIMIT 20
    """, (now_apple, end_apple)).fetchall()
    con.close()
except Exception:
    set_item(drawing="off")
    raise SystemExit(0)

if not rows:
    set_item(drawing="off")
    raise SystemExit(0)

# Prefer timed events within 36h; fallback to all-day or later timed event
timed = [r for r in rows if r[3] == 0 and (r[0] - now_apple) <= 36 * 3600]
chosen = timed[0] if timed else rows[0]

start_ts = chosen[0] + APPLE_EPOCH
end_ts = chosen[1] + APPLE_EPOCH
title = " ".join(str(chosen[2]).split())
all_day = int(chosen[3] or 0)

now_dt = datetime.datetime.fromtimestamp(now_ts)
start_dt = datetime.datetime.fromtimestamp(start_ts)
day_diff = (start_dt.date() - now_dt.date()).days

if all_day:
    prefix = "오늘" if day_diff <= 0 else ("내일" if day_diff == 1 else start_dt.strftime("%m/%d"))
    set_item("on", "󰃭", "0xff71717a", f"{prefix} · {title}", "0xffa1a1aa")
elif start_ts <= now_ts < end_ts:
    set_item("on", "●", "0xff4ade80", f"NOW {title}", "0xfff4f4f5")
else:
    mins = int((start_ts - now_ts) // 60)
    if mins < 60:
        set_item("on", "󰃭", "0xfffbbf24", f"{mins}m · {title}", "0xfffbbf24")
    elif day_diff == 0:
        set_item("on", "󰃭", "0xffa1a1aa", f"{start_dt.strftime('%H:%M')} {title}", "0xffd4d4d8")
    elif day_diff == 1:
        set_item("on", "󰃭", "0xff71717a", f"내일 {start_dt.strftime('%H:%M')} {title}", "0xffa1a1aa")
    else:
        set_item("on", "󰃭", "0xff71717a", f"{start_dt.strftime('%m/%d %H:%M')} {title}", "0xffa1a1aa")
PYEOF
