"""Audit one completed web84 run. Write per-seat metrics without room secrets."""
import csv
import json
import re
import statistics
import sys
from pathlib import Path


def main():
    data = Path(sys.argv[1]).read_text()
    count = int(sys.argv[3]) if len(sys.argv) > 3 else 30
    rows = []
    for line in data.splitlines():
        if not line.startswith("STATS84 "):
            continue
        header, payload = line.split("{", 1)
        row = dict(re.findall(r"(\w+)=(\w+|-\d+)", header))
        row = {key: int(value == "true") if key == "server" else int(value)
               for key, value in row.items()}
        row.update(json.loads("{" + payload))
        rows.append(row)
    rows.sort(key=lambda r: r["slot"])
    if not rows:
        raise SystemExit("Missing test data")
    with open(sys.argv[2], "w", newline="") as out:
        writer = csv.DictWriter(out, fieldnames=rows[0].keys(), lineterminator="\n")
        writer.writeheader()
        writer.writerows(rows)
    print("seats", len(rows), "successful returns", data.count("RESULT84 true"))
    print("missing", sum(r["missing"] for r in rows), "of", sum(r["frames"] for r in rows))
    for k in ("ms", "heard", "gap", "audio_gap", "peak", "delta", "skipped"):
        values = [r[k] for r in rows if r["slot"] != 1 or k not in ("ms", "heard")]
        if values:
            print(k, min(values), statistics.median(values), max(values))
    for k in ("sent", "played", "dropped", "concealed"):
        print(k, sum(r[k] for r in rows))
    assert [r["slot"] for r in rows] == list(range(1, count+1))
    assert data.count("CRASH84") == 1 and data.count("RESULT84 true") == count-1
    assert "ERROR:" not in data and "failure" not in data and "leaked at exit" not in data
    assert rows[0]["server"] and rows[0]["members"] == count
    assert [r["slot"] for r in rows[1:] if r["server"]] == [2]
    for r in rows:
        assert r["members"] == count - int(r["slot"] != 1)
        assert r["zone"] == 36 and r["frames"] > 0 and not r["silent"] and r["peak"] <= 8
        assert r["played"] > 0 and r["missing"] < r["frames"] * .01
        if r["slot"] != 1:
            assert 0 < r["ms"] <= r["heard"]
    print("RTC84 PASS")


if __name__ == "__main__":
    main()
