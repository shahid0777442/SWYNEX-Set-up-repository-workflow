#!/usr/bin/env python3
"""Validate practice-data.csv against data-dictionary rules.
Usage: validate_data.py <input.csv> [--out output/validated-data.csv]
Exit 0 = valid, 1 = invalid, 2 = usage/file error."""
import csv, sys, re, json, hashlib, os
STAGES = {"received", "processing", "shipped", "complete"}
STATUSES = {"open", "pending", "closed"}
COLS = ["run_id", "stage", "status", "duration_seconds", "version"]

def validate(path):
    errors = []
    try:
        with open(path, newline="") as f:
            rows = list(csv.DictReader(f))
            f.seek(0)
            header = next(csv.reader(f), [])
    except FileNotFoundError:
        return None, ["file not found"]
    if header != COLS:
        errors.append(f"header mismatch: {header}")
    if not rows:
        errors.append("no data rows (empty input)")
    seen = set()
    for i, r in enumerate(rows, start=2):
        rid = r.get("run_id") or ""
        if not re.fullmatch(r"RUN-\d{4}", rid): errors.append(f"line {i}: bad run_id '{rid}'")
        if rid in seen: errors.append(f"line {i}: duplicate run_id {rid}")
        seen.add(rid)
        if r.get("stage") not in STAGES: errors.append(f"line {i}: bad stage '{r.get('stage')}'")
        if r.get("status") not in STATUSES: errors.append(f"line {i}: bad status '{r.get('status')}'")
        d = r.get("duration_seconds") or ""
        if not d.isdigit() or int(d) < 0: errors.append(f"line {i}: duration_seconds must be a non-negative integer, got '{d}'")
        if not re.fullmatch(r"Version \d+", r.get("version") or ""): errors.append(f"line {i}: bad version '{r.get('version')}'")
    return rows, errors

if __name__ == "__main__":
    if len(sys.argv) < 2: print("usage: validate_data.py <csv> [--out path]"); sys.exit(2)
    rows, errs = validate(sys.argv[1])
    if errs:
        print(f"INVALID ({len(errs)} error(s))"); [print("  -", e) for e in errs]; sys.exit(1)
    print(f"VALID: {len(rows)} rows checked, 0 errors")
    if "--out" in sys.argv:
        out = sys.argv[sys.argv.index("--out") + 1]
        os.makedirs(os.path.dirname(out) or ".", exist_ok=True)
        with open(out, "w", newline="") as f:
            w = csv.DictWriter(f, fieldnames=COLS); w.writeheader(); w.writerows(rows)
        sha = hashlib.sha256(open(sys.argv[1], "rb").read()).hexdigest()
        json.dump({"source": os.path.basename(sys.argv[1]), "rows": len(rows), "sha256_of_input": sha},
                  open(os.path.join(os.path.dirname(out), "release-manifest.json"), "w"), indent=2)
