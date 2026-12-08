from datetime import datetime
import fcntl
import json
import os
import subprocess
import sys
import time
from pathlib import Path

AERO = "/opt/homebrew/bin/aerospace"
GEOMETRY = Path(__file__).with_name("desk-window-geometry")
LAST_RUN = Path(__file__).with_name("restore-desk-layout.last.log")
RECOVERABLE = (OSError, RuntimeError, ValueError, subprocess.TimeoutExpired)
CMUX = "/Applications/cmux.app/Contents/Resources/bin/cmux"
# Monitor, overflow workspace, and tile order for each preset workspace.
TILES = {
    "1": ("LS27B61x", "2", ("terminal",)),
    "5": ("ULTRON 2760G", "6", ("chrome", "notes")),
    "9": ("Built-in Retina Display", "8", ("chat", "monitor", "music")),
}
# Label, bundle identifier, target workspace, and optional exact title.
WINDOWS = {
    "terminal": ("cmux", "com.cmuxterm.app", "1", None),
    "chrome": ("Chrome", "com.google.Chrome", "5", None),
    "notes": ("Obsidian", "md.obsidian", "5", None),
    "chat": ("카카오톡", "com.kakao.KakaoTalkMac", "9", "카카오톡"),
    "monitor": ("Token Monitor", "com.javis.tokenmonitor", "9", "Token Monitor"),
    "music": ("Apple Music", "com.apple.Music", "9", None),
    "history": ("Token Monitor 내역", "com.javis.tokenmonitor", "9", "Token Monitor — Quota history"),
}


def aero(*args, allow_no_focus=False):
    env = os.environ.copy()
    env.pop("AEROSPACE_WINDOW_ID", None)
    env.pop("AEROSPACE_WORKSPACE", None)
    result = subprocess.run(
        [AERO, *map(str, args)], capture_output=True, text=True, timeout=10, env=env,
    )
    if result.returncode:
        detail = result.stderr.strip() or result.stdout.strip() or "명령 실패"
        if allow_no_focus and result.returncode == 2 and detail == "No window is focused":
            return ""
        raise RuntimeError(f"{args[0]}: {detail}")
    return result.stdout.strip()


def list_windows():
    for attempt in range(3):
        try:
            return json.loads(aero(
                "list-windows", "--all", "--format",
                "%{window-id} %{app-bundle-id} %{window-title} %{workspace} %{window-layout} %{window-is-fullscreen}",
                "--json",
            ))
        except (RuntimeError, ValueError):
            if attempt == 2:
                raise
            time.sleep(0.15)


def select_windows(windows, keys):
    selected = {}
    for key in keys:
        _, bundle, workspace, title = WINDOWS[key]
        candidates = [
            w for w in windows
            if w["app-bundle-id"] == bundle and (title is None or w.get("window-title") == title)
        ]
        if candidates:
            selected[key] = min(candidates, key=lambda w: (
                w["workspace"] != workspace,
                (w["window-layout"] or "").startswith("macos_native"),
                (w["window-layout"] == "floating") != (key == "history"),
                -w["window-id"],
            ))
    return selected


def run_command(*args):
    result = subprocess.run(args, capture_output=True, text=True, timeout=10)
    if result.returncode:
        raise RuntimeError(result.stderr.strip() or f"{Path(args[0]).name} 명령 실패")
    return result.stdout.strip()


def wait_for_windows(ready, seconds):
    deadline = time.monotonic() + seconds
    while True:
        windows = list_windows()
        if ready(windows) or time.monotonic() >= deadline:
            return windows
        time.sleep(0.25)


def ensure_windows(windows, keys, problems, details):
    selected = select_windows(windows, keys)
    missing = [key for key in keys if key not in selected and key != "history"]
    for key in missing:
        label, bundle, _, title = WINDOWS[key]
        try:
            if run_command(GEOMETRY, "restore-minimized", bundle, title or "") == "restored":
                details.append(f"minimized: {label} restored")
                continue
        except RECOVERABLE as error:
            details.append(f"minimized: {label}: {error}")
        try:
            if key == "monitor":
                run_command("/usr/bin/open", "-n", "-b", bundle)
            else:
                run_command("/usr/bin/open", "-b", bundle)
        except RECOVERABLE as error:
            details.append(f"open: {label}: {error}")

    if missing:
        windows = wait_for_windows(lambda items: set(missing) <= select_windows(items, keys).keys(), 6)
        selected = select_windows(windows, keys)

    for key, command in (
        ("terminal", (CMUX, "new-window")),
        ("chrome", ("/usr/bin/open", "-n", "-b", WINDOWS["chrome"][1], "--args", "--new-window", "about:blank")),
    ):
        if key in missing and key not in selected:
            try:
                run_command(*command)
            except RECOVERABLE as error:
                details.append(f"fallback: {WINDOWS[key][0]}: {error}")
    if missing and not set(missing) <= selected.keys():
        windows = wait_for_windows(lambda items: set(missing) <= select_windows(items, keys).keys(), 6)
        selected = select_windows(windows, keys)

    for key in missing:
        if key not in selected:
            problems.append(f"{WINDOWS[key][0]} 창을 열 수 없어요.")
    return selected


def move_extra_tiles(workspace, overflow, keep):
    for window in list_windows():
        if (window["workspace"] == workspace and window["window-id"] not in keep
                and (window["window-layout"] or "").endswith(("_tiles", "_accordion"))):
            aero("move-node-to-workspace", "--window-id", window["window-id"], overflow)


def left_to_right(ids):
    if len(ids) == 1:
        return ids.copy()
    for _ in range(8):
        frames = json.loads(subprocess.check_output([GEOMETRY, *map(str, ids)], text=True, timeout=5))
        if len(frames) == len(ids) and len({frame[1] for frame in frames}) == len(ids):
            return [frame[0] for frame in sorted(frames, key=lambda frame: frame[1])]
        time.sleep(0.15)
    raise RuntimeError("화면에서 타일 창의 순서를 확인할 수 없어요.")


def place_window(key, window):
    window_id = window["window-id"]
    _, bundle, target, _ = WINDOWS[key]
    state = window["window-layout"] or ""
    if state == "macos_native_window_of_hidden_app":
        run_command("/usr/bin/open", "-b", bundle)
    elif state.startswith("macos_native") and "fullscreen" in state:
        aero("macos-native-fullscreen", "--window-id", window_id, "off")

    if state.startswith("macos_native"):
        def ready(items):
            return any(w["window-id"] == window_id and not (w["window-layout"] or "").startswith("macos_native")
                       for w in items)

        windows = wait_for_windows(ready, 4)
        if not ready(windows):
            raise RuntimeError("macOS 창 상태가 해제되지 않았어요.")
        window = next(w for w in windows if w["window-id"] == window_id)

    if window["window-is-fullscreen"]:
        aero("fullscreen", "--window-id", window_id, "off")
    should_float = key == "history"
    if (window["window-layout"] == "floating") != should_float:
        aero("layout", "--window-id", window_id, "floating" if should_float else "tiling")
    if window["workspace"] != target:
        aero("move-node-to-workspace", "--window-id", window_id, target)


def arrange_workspace(workspace, overflow, keys, selected):
    ids = [selected[key]["window-id"] for key in keys if key in selected]
    if not ids:
        return False

    move_extra_tiles(workspace, overflow, {w["window-id"] for w in selected.values()})
    aero("workspace", workspace)
    aero("flatten-workspace-tree", "--workspace", workspace)
    aero("layout", "--workspace", workspace, "--root", "h_tiles")
    order = left_to_right(ids)
    for index, window_id in enumerate(ids):
        current_index = order.index(window_id)
        while current_index > index:
            aero("swap", "--window-id", window_id, "dfs-prev")
            order[current_index], order[current_index - 1] = order[current_index - 1], order[current_index]
            current_index -= 1
    aero("balance-sizes", "--workspace", workspace)

    if workspace == "9" and len(ids) == len(keys):
        # Restore widths of 400, 341 and 1063 points on the built-in panel.
        # Each resize redistributes its delta equally to the other two tiles.
        for window_id, adjustment in zip(ids, ("-135", "-173", "+307")):
            aero("resize", "--window-id", window_id, "width", adjustment)

    def correct_tiles(windows):
        actual = [w["window-id"] for w in windows if w["workspace"] == workspace
                  and (w["window-layout"] or "").endswith(("_tiles", "_accordion"))]
        return set(actual) == set(ids)

    if not correct_tiles(wait_for_windows(correct_tiles, 1.2)):
        raise RuntimeError("타일 창이 배치 도중 바뀌었어요.")
    return True


def reconcile_window(key, window, details):
    try:
        place_window(key, window)
        return window
    except RECOVERABLE as error:
        details.append(f"{WINDOWS[key][0]} first attempt: {error}")
    refreshed = select_windows(list_windows(), (key,)).get(key)
    if refreshed is None:
        raise RuntimeError("창을 다시 찾을 수 없어요.")
    place_window(key, refreshed)
    return refreshed


def reconcile_workspace(workspace, overflow, keys, selected, details):
    try:
        return arrange_workspace(workspace, overflow, keys, selected)
    except RECOVERABLE as error:
        details.append(f"workspace {workspace} first attempt: {error}")
        time.sleep(0.3)
        current_ids = {w["window-id"] for w in list_windows() if w["workspace"] == workspace}
        remaining = [key for key in keys if key in selected and selected[key]["window-id"] not in current_ids]
        if remaining:
            for key in remaining:
                selected[key] = reconcile_window(key, selected[key], details)
        return arrange_workspace(workspace, overflow, keys, selected)


def restore(check_only, details):
    monitors = json.loads(aero("list-monitors", "--format", "%{monitor-name}", "--json"))
    available = {m["monitor-name"] for m in monitors}
    workspaces = {ws: spec for ws, spec in TILES.items() if spec[0] in available}
    if not workspaces:
        raise RuntimeError("프리셋에 등록된 화면이 연결되어 있지 않아요.")

    keys = [key for key in WINDOWS if WINDOWS[key][2] in workspaces]
    windows = list_windows()
    if check_only:
        selected = select_windows(windows, keys)
        print("Preset windows:", {key: w["window-id"] for key, w in selected.items()})
        return

    problems = []
    focused = aero("list-windows", "--focused", "--format", "%{window-id}", allow_no_focus=True)
    selected = ensure_windows(windows, keys, problems, details)
    for key, window in list(selected.items()):
        try:
            selected[key] = reconcile_window(key, window, details)
        except RECOVERABLE as error:
            details.append(f"{WINDOWS[key][0]}: {error}")
            if key != "history":
                problems.append(f"{WINDOWS[key][0]} 창 배치가 완료되지 않았어요.")
            del selected[key]

    for workspace, (_, overflow, tile_keys) in workspaces.items():
        try:
            arranged = reconcile_workspace(workspace, overflow, tile_keys, selected, details)
            result = "arranged" if arranged else "no available preset windows"
            details.append(f"workspace {workspace}: {result}")
        except RECOVERABLE as error:
            details.append(f"workspace {workspace}: {error}")
            problems.append(f"워크스페이스 {workspace} 배치가 완료되지 않았어요.")

    ids = [str(w["window-id"]) for key, w in selected.items() if key != "history"]
    if ids:
        try:
            aero("focus", "--window-id", focused if focused in ids else ids[0])
        except RECOVERABLE as error:
            details.append(f"final focus: {error}")

    if "history" in selected:
        history = selected["history"]
        try:
            run_command(
                GEOMETRY, "place", str(history["window-id"]), history["window-title"], "3253", "317", "310", "393",
            )
        except RECOVERABLE as error:
            details.append(f"optional history: {error}")

    if problems:
        raise RuntimeError("\n".join(dict.fromkeys(problems)))


def notify(message):
    subprocess.run(
        ["/usr/bin/osascript", "-e", 'on run argv\ndisplay notification (item 1 of argv) with title "AeroSpace"\nend run', message],
        capture_output=True, timeout=5, check=False,
    )


if __name__ == "__main__":
    check_only = sys.argv[1:] == ["--check"]
    with Path(__file__).with_suffix(".lock").open("a") as lock:
        try:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError:
            sys.exit(0)
        details = []
        status = "ok"
        try:
            restore(check_only, details)
        except RECOVERABLE as error:
            status = "incomplete"
            details.append(str(error))
            print(error, file=sys.stderr)
            if sys.argv[1:] == ["--hotkey"]:
                notify(str(error))
            sys.exit(1)
        finally:
            if not check_only:
                report = [f"{datetime.now().astimezone().isoformat(timespec='seconds')} {status}", *details]
                LAST_RUN.write_text("\n".join(report) + "\n")
