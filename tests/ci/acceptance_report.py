#!/usr/bin/env python3
"""
Acceptance report for Universal Geodetic Kernel profiles

- Loads a profile TOML and GCP CSV.
- Uses the Python bindings to run the configured transform and computes
  median and P95 geodesic error (meters) vs the published new-datum coordinates.
- Optionally enforces acceptance thresholds (median <= 0.10 m, P95 <= 0.25 m).

CSV schema (header):
old_lat,old_lon,old_h,new_lat,new_lon,new_h,frame_id,epoch,source_id,source_accuracy_m,point_id
"""

import argparse
import csv
import os
import statistics
import sys
from typing import List, Tuple

try:
    import tomli  # Python 3.11: tomllib
except Exception as e:
    print("ERROR: tomli is required. pip install tomli", file=sys.stderr)
    raise


def percentile(vals: List[float], p: float) -> float:
    """Compute percentile p (0..100) using nearest-rank interpolation."""
    if not vals:
        return float("nan")
    if p <= 0:
        return min(vals)
    if p >= 100:
        return max(vals)
    xs = sorted(vals)
    k = (len(xs) - 1) * (p / 100.0)
    f = int(k)
    c = min(f + 1, len(xs) - 1)
    if f == c:
        return xs[f]
    d0 = xs[f] * (c - k)
    d1 = xs[c] * (k - f)
    return d0 + d1


def load_profile(path: str):
    with open(path, "rb") as f:
        return tomli.load(f)


def read_gcps(path: str) -> List[Tuple[float, float, float, float, float, float]]:
    rows: List[Tuple[float, float, float, float, float, float]] = []
    with open(path, newline="") as fh:
        r = csv.DictReader(fh)
        for row in r:
            try:
                old_lat = float(row["old_lat"])
                old_lon = float(row["old_lon"])
                old_h = float(row.get("old_h", 0.0) or 0.0)
                new_lat = float(row["new_lat"])
                new_lon = float(row["new_lon"])
                new_h = float(row.get("new_h", 0.0) or 0.0)
                rows.append((old_lat, old_lon, old_h, new_lat, new_lon, new_h))
            except Exception:
                # Skip malformed rows
                continue
    return rows


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--profile", default="profiles/nad27_ucsc.toml", help="Path to profile TOML")
    ap.add_argument("--from-id", default=None, help="Source CRS id; defaults to profile datum.id")
    ap.add_argument("--to-id", default=None, help="Target CRS id; defaults to first profile.targets.frames[]")
    ap.add_argument("--strict", action="store_true", help="Enforce acceptance thresholds (median≤0.10m, P95≤0.25m)")
    args = ap.parse_args()

    if not os.path.exists(args.profile):
        print(f"ERROR: Profile not found: {args.profile}", file=sys.stderr)
        return 2

    prof = load_profile(args.profile)
    datum_id = args.from_id or prof.get("datum", {}).get("id")
    frames = (prof.get("targets", {}) or {}).get("frames") or []
    to_id = args.to_id or (frames[0] if frames else None)
    gcp_csv = (prof.get("validation", {}) or {}).get("gcp_csv")

    if not datum_id:
        print("ERROR: datum.id missing in profile and --from-id not provided", file=sys.stderr)
        return 2
    if not to_id:
        print("ERROR: targets.frames empty in profile and --to-id not provided", file=sys.stderr)
        return 2
    if not gcp_csv or not os.path.exists(gcp_csv):
        print(f"WARNING: GCP CSV missing or not found: {gcp_csv}; nothing to validate.", file=sys.stderr)
        return 0

    rows = read_gcps(gcp_csv)
    if not rows:
        print("INFO: No GCP rows present; acceptance metrics not computed.")
        return 0

    try:
        # Python bindings to Rust engine
        from geodetic import GeodeticRegistry, Geodetic  # type: ignore
    except Exception as e:
        print("ERROR: Failed to import geodetic Python extension. Have you run `maturin develop -m python/pyproject.toml`?", file=sys.stderr)
        print(f"Details: {e}", file=sys.stderr)
        return 3

    reg = GeodeticRegistry()
    reg.load_profile(args.profile)
    tf = reg.get_transform(datum_id, to_id)

    errs: List[float] = []
    for old_lat, old_lon, old_h, new_lat, new_lon, new_h in rows:
        p_old = Geodetic(old_lat, old_lon, old_h, datum_id)
        p_pred = tf.forward(p_old)
        p_new = Geodetic(new_lat, new_lon, new_h, to_id)
        d_m = p_pred.distance_wgs84(p_new)
        errs.append(d_m)

    med = statistics.median(errs)
    p95 = percentile(errs, 95.0)

    print(f"Acceptance metrics: median={med:.3f} m, P95={p95:.3f} m over {len(errs)} pairs")

    if args.strict:
        ok = True
        if not (med <= 0.10):
            print(f"FAIL: median {med:.3f} m exceeds 0.10 m target", file=sys.stderr)
            ok = False
        if not (p95 <= 0.25):
            print(f"FAIL: P95 {p95:.3f} m exceeds 0.25 m target", file=sys.stderr)
            ok = False
        return 0 if ok else 1

    return 0


if __name__ == "__main__":
    sys.exit(main())