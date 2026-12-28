"""Measure two disposable Solo trees in alternating order on a Linux GL display.

    python3 tools/bench140.py /path/115/game /path/140/game /tmp/results140
"""
import csv
import json
import os
from pathlib import Path
import statistics
import subprocess
import sys
import tempfile


def parse(log, version, run):
    start = None
    scenes = {}
    records = []
    for line in log.splitlines():
        if line.startswith("START140 "):
            start = json.loads(line[9:])
        if line.startswith("RECHECK "):
            frame = json.loads(line[8:])
            scenes[frame[0]] = frame
        if line.startswith("VIS140 "):
            vis = json.loads(line[7:])
            if not start or start[-1] != "home":
                raise ValueError("Missing or rejected V input")
            records.append([version, run, *scenes[vis[0]], *vis[1:], *start])
        if line.startswith(("SCRIPT ERROR", "ERROR:")) and "shader cache folder" not in line:
            raise ValueError(line)
    required = {"Station", "Early", "Street", "Vehicle", "Platform"}
    if {r[2] for r in records} != required or len(records) != 5:
        raise ValueError("Incomplete scene capture")
    return records


def write(rows, target):
    with target.open("x", encoding="utf-8") as stream:
        writer = csv.writer(stream, lineterminator="\n")
        writer.writerow("revision run scene frame_median_ms frame_p95_ms logic_median_us logic_p95_us draws primitives static_bytes nodes first_frame_ms first_V_ms page".split())
        writer.writerows(rows)
    for scene in sorted({r[2] for r in rows}):
        for version in [115, 140]:
            values = [r[4] for r in rows if r[0] == version and r[2] == scene]
            print(scene, version, "P95 ms min/median/max", min(values), statistics.median(values), max(values))


def main(old, new, result):
    result = Path(result).resolve()
    result.mkdir(parents=True, exist_ok=False)
    projects = [(140, Path(new).resolve()), (115, Path(old).resolve())]
    rows = []
    with tempfile.TemporaryDirectory() as temp:
        for i in range(1, 6):
            for version, project in (projects if i % 2 else projects[::-1]):
                output = result / f"{version}-{i}.txt"
                data = Path(temp) / str(version)
                data.mkdir(exist_ok=True)
                env = dict(os.environ, XDG_DATA_HOME=str(data), LIBGL_ALWAYS_SOFTWARE="1",
                           LP_NUM_THREADS="4", BBU_STILLS="0")
                cmd = ["godot", "--path", str(project), "--xr-mode", "off",
                       "--audio-driver", "Dummy", "--rendering-method", "gl_compatibility",
                       "--resolution", "640x360", "--disable-vsync", "--script",
                       str(Path(__file__).with_suffix(".gd").resolve())]
                with output.open("x") as f:
                    subprocess.run(cmd, check=True, stdout=f, stderr=subprocess.STDOUT,
                                   env=env, timeout=240)
                rows.extend(parse(output.read_text(), version, i))
    write(rows, result / "perf140.csv")


if __name__ == "__main__":
    main(*sys.argv[1:])
