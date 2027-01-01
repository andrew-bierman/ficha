#!/usr/bin/env python3
"""Helpers for verify-widget-render.sh: place Ficha widgets on a simulator Home Screen and judge screenshots."""
import plistlib
import struct
import subprocess
import sys
import tempfile
import uuid
from pathlib import Path


def widget(size):
    unique = str(uuid.uuid4()).upper()
    return {
        "bundleIdentifier": "com.biermancollective.ficha.app.widget",
        "containerBundleIdentifier": "com.biermancollective.ficha.app",
        "widgetIdentifier": "FichaWidget",
        "elementType": "widget",
        "iconType": "custom",
        "gridSize": size,
        "allowsExternalSuggestions": False,
        "allowsSuggestions": False,
        "displayIdentifier": str(uuid.uuid4()).upper(),
        "uniqueIdentifier": unique,
    }


def layout(springboard, sizes):
    """One Home Screen page per comma group, e.g. "medium,large/small"."""
    for name in ("IconState.plist", "DesiredIconState.plist"):
        path = Path(springboard) / name
        state = plistlib.loads(path.read_bytes())
        state["iconLists"] = [[widget(size) for size in page.split(",")] for page in sizes.split("/")]
        path.write_bytes(plistlib.dumps(state, fmt=plistlib.FMT_BINARY))


def pixels(png):
    with tempfile.TemporaryDirectory(dir=Path(png).parent) as folder:
        bmp = Path(folder) / "shot.bmp"
        subprocess.run(["sips", "-s", "format", "bmp", str(png), "--out", str(bmp)], check=True, capture_output=True)
        data = bmp.read_bytes()
    offset = struct.unpack_from("<I", data, 10)[0]
    width, height = struct.unpack_from("<ii", data, 18)
    step = struct.unpack_from("<H", data, 28)[0] // 8
    stride = (width * step + 3) // 4 * 4

    def luma(x, y):
        row = y if height < 0 else height - 1 - y
        at = offset + row * stride + x * step
        return (data[at] * 11 + data[at + 1] * 59 + data[at + 2] * 30) // 100

    return width, abs(height), luma


def edges(luma, rect):
    """Share of sampled pixels that sit on an edge. A blank card, flat or gradient, has almost none."""
    left, top, right, bottom = rect
    # Stay clear of the rounded border the system draws around every widget.
    dx, dy = int((right - left) * 0.08), int((bottom - top) * 0.08)
    hits = total = 0
    for y in range(top + dy, bottom - dy, 2):
        for x in range(left + dx, right - dx, 2):
            value = luma(x, y)
            total += 1
            if abs(value - luma(x + 2, y)) > 24 or abs(value - luma(x, y + 2)) > 24:
                hits += 1
    return hits / total


def check(shots, names, rects):
    """rects: "label=l,t,r,b;..." in screenshot pixels. Exits 1 when any preset drew an empty widget."""
    boxes = {label: tuple(map(int, box.split(","))) for label, box in (part.split("=") for part in rects.split(";"))}
    presets = Path(names).read_text().splitlines()
    blank = []
    seen = {label: set() for label in boxes}
    for index, preset in enumerate(presets):
        shot = Path(shots) / f"{index:03d}.png"
        luma = pixels(shot)[2]
        for label, box in boxes.items():
            share = edges(luma, box)
            print(f"{index:03d}\t{label}\t{share:.4f}\t{preset}")
            # A blank card scores 0; a sparse layout on an extra-large card can be under 0.002.
            seen[label].add(share)
            if share < 0.0003:
                blank.append(f"{preset} ({label})")
    print(f"checked {len(presets)} presets in {len(boxes)} sizes, {len(blank)} blank")
    for entry in blank:
        print(f"BLANK: {entry}")
    # Different presets look different. Near-identical pictures mean the widgets were not on screen.
    static = [label for label, shares in seen.items() if len(shares) < len(presets) / 4]
    if static:
        sys.exit(f"screenshots barely change for {', '.join(static)}: the widgets were not drawing the sweep")
    sys.exit(1 if blank or not presets else 0)


if __name__ == "__main__":
    {"layout": layout, "check": check}[sys.argv[1]](*sys.argv[2:])
