"""Swap with a neighbor, or change the split direction."""
import fcntl
import json
import os
import subprocess
import sys


def herdr(*args):
    binary = os.environ.get("HERDR_BIN_PATH") or "herdr"
    result = subprocess.run([binary, *args], capture_output=True, text=True)
    try:
        response = json.loads(result.stdout)
    except ValueError as error:
        raise RuntimeError(result.stderr.strip() or result.stdout.strip()) from error
    if "error" in response:
        raise RuntimeError(response["error"]["message"])
    return response["result"]


def swap(pane, target):
    herdr("pane", "swap", "--source-pane", pane, "--target-pane", target)


def place(pane, tab, target, split, ratio=0.5):
    herdr("pane", "move", pane, "--tab", tab, "--target-pane", target,
          "--split", split, "--ratio", str(ratio), "--focus")


def move_pane(direction):
    pane = herdr("pane", "current", "--current")["pane"]["pane_id"]
    neighbor = herdr("pane", "neighbor", "--pane", pane, "--direction", direction)["neighbor"]
    layout = neighbor["layout"]
    if layout["zoomed"] or layout["focused_pane_id"] != pane:
        return
    if target := neighbor.get("neighbor_pane_id"):
        swap(pane, target)
        return

    rects = {item["pane_id"]: item["rect"] for item in layout["panes"]}
    source = rects[pane]
    sideways = direction in ("left", "right")
    axis, size = ("x", "width") if sideways else ("y", "height")
    across, span = ("y", "height") if sideways else ("x", "width")
    split, original_split = ("right", "down") if sideways else ("down", "right")
    # Find a pane on the other axis with the same span along this axis.
    target = next((
        item for item, rect in rects.items()
        if rect[axis] == source[axis] and rect[size] == source[size]
        and (rect[across] + rect[span] == source[across]
             or source[across] + source[span] == rect[across])
    ), None)
    if target is None:
        return

    tab = layout["tab_id"]
    herdr("pane", "move", pane, "--new-tab", "--no-focus")
    try:
        place(pane, tab, target, split)
    except RuntimeError:
        if herdr("pane", "get", pane)["pane"]["tab_id"] != tab:
            target_rect = rects[target]
            source_was_first = source[across] < target_rect[across]
            first_size = source[span] if source_was_first else target_rect[span]
            ratio = first_size / (source[span] + target_rect[span])
            place(pane, tab, target, original_split, ratio)
            if source_was_first:
                swap(pane, target)
        raise
    if direction in ("left", "up"):
        swap(pane, target)


if __name__ == "__main__":
    direction, = sys.argv[1:]
    if direction not in ("left", "right", "up", "down"):
        sys.exit("Expected left, right, up, or down")
    # Ignore another key press while an earlier move is in progress.
    with open(__file__, "rb") as lock:
        try:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError:
            sys.exit(0)
        move_pane(direction)
