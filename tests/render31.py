"""Compare rendered Godot view logs. Measures submissions and primitives, never headset FPS."""
import sys
from pathlib import Path

VIEWS = ("Station", "Level-1", "Level-6", "Level-12", "Level-17", "Level-22",
         "Level-24", "Curtain", "Level-28", "Dead-Tide", "Nightwire", "GPS")


def parse(filename):
    views = {}
    for line in Path(filename).read_text(encoding="utf-8").splitlines():
        if "ERROR:" in line or "leaked at exit" in line:
            raise SystemExit(f"{filename} contains a runtime error: {line}")
        if line.startswith("VIEW "):
            _, name, calls, primitives = line.split()
            pair = int(calls), int(primitives)
            if name in views or min(pair) <= 0:
                raise SystemExit(f"Duplicate or empty view in {filename}: {name}")
            views[name] = pair
    missing = set(VIEWS) - views.keys()
    if missing:
        raise SystemExit(f"Missing views in {filename}: {sorted(missing)}")
    return views


if __name__ == "__main__":
    if len(sys.argv) != 3:
        raise SystemExit("Usage: python3 tests/render31.py baseline.log candidate.log")
    before, after = map(parse, sys.argv[1:])
    regressions = []
    for key in VIEWS:
        a, b = before[key], after[key]
        print(f"| {key} | {a[0]} → {b[0]} | {a[1]} → {b[1]} |")
        if any(new > old for old, new in zip(a, b)):
            regressions.append(key)
    if regressions:
        raise SystemExit(f"Render budget exceeded: {regressions}")
