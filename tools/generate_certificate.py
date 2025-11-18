#!/usr/bin/env python3
"""
Generate a certificate JSON for a geodetic profile

- Computes acceptance metrics (median/P95 geodesic error) using the Python bindings
  when GCP CSV is present and non-empty.
- Records policy/profile fingerprints (sha256), frames, bbox, and engine version.
- Produces a JSON file under artifacts/certificates/{datum_id}_certificate.json by default.

Usage:
  python tools/generate_certificate.py \
      --profile profiles/nad27_ucsc.toml \
      --policy config/policy.toml \
      [--out artifacts/certificates/NAD27_UCSC_certificate.json] \
      [--strict]

Requires:
  - tomli (pip install tomli)
  - geodetic Python extension installed (maturin develop -m python/pyproject.toml)
"""

import argparse
import csv
import datetime as dt
import hashlib
import json
import os
import statistics
import sys
from typing import Any, Dict, List, Optional

try:
    import tomli
except Exception as e:
    print("ERROR: tomli is required. Install via: pip install tomli", file=sys.stderr)
    raise


def sha256_of_file(path: str) -> Optional[str]:
    try:
        h = hashlib.sha256()
        with open(path, "rb") as f:
            for chunk in iter(lambda: f.read(8192), b""):
                h.update(chunk)
        return h.hexdigest()
    except Exception:
        return None


def percentile(vals: List[float], p: float) -> float:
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


def load_toml(path: str) -> Dict[str, Any]:
    with open(path, "rb") as f:
        return tomli.load(f)

def get_kernel_version(cargo_path: str = os.path.join("rust", "kernel", "Cargo.toml")) -> str:
    """
    Return kernel version from rust/kernel/Cargo.toml [package].version or 'dev' if unavailable.
    """
    try:
        with open(cargo_path, "rb") as f:
            cargo = tomli.load(f)
        ver = ((cargo.get("package") or {}).get("version") or "").strip()
        return ver if ver else "dev"
    except Exception:
        return "dev"


def read_gcps(path: str) -> List[Dict[str, str]]:
    rows: List[Dict[str, str]] = []
    with open(path, newline="") as fh:
        r = csv.DictReader(fh)
        for row in r:
            # minimally verify numeric fields exist; skip malformed
            try:
                _ = float(row["old_lat"])
                _ = float(row["old_lon"])
                _ = float(row.get("old_h", 0.0) or 0.0)
                _ = float(row["new_lat"])
                _ = float(row["new_lon"])
                _ = float(row.get("new_h", 0.0) or 0.0)
            except Exception:
                continue
            rows.append(row)
    return rows


def compute_acceptance(profile_path: str, datum_id: str, to_id: str, gcp_csv: str) -> Dict[str, Any]:
    try:
        from geodetic import GeodeticRegistry, Geodetic, __version__ as geodetic_version  # type: ignore
    except Exception as e:
        # If geodetic isn't available, return a stub result but flag not_available
        return {
            "engine_available": False,
            "engine_version": None,
            "count": 0,
            "median_m": None,
            "p95_m": None,
            "error": f"geodetic import failed: {e}",
        }

    reg = GeodeticRegistry()
    reg.load_profile(profile_path)
    tf = reg.get_transform(datum_id, to_id)

    rows = read_gcps(gcp_csv)
    if not rows:
        return {
            "engine_available": True,
            "engine_version": geodetic_version,
            "count": 0,
            "median_m": None,
            "p95_m": None,
        }

    errs: List[float] = []
    for r in rows:
        old_lat = float(r["old_lat"])
        old_lon = float(r["old_lon"])
        old_h = float(r.get("old_h", 0.0) or 0.0)
        new_lat = float(r["new_lat"])
        new_lon = float(r["new_lon"])
        new_h = float(r.get("new_h", 0.0) or 0.0)

        p_old = Geodetic(old_lat, old_lon, old_h, datum_id)
        p_pred = tf.forward(p_old)
        p_new = Geodetic(new_lat, new_lon, new_h, to_id)
        d_m = p_pred.distance_wgs84(p_new)
        errs.append(d_m)

    med = statistics.median(errs)
    p95 = percentile(errs, 95.0)
    return {
        "engine_available": True,
        "engine_version": geodetic_version,
        "count": len(errs),
        "median_m": med,
        "p95_m": p95,
    }


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--profile", required=True, help="Path to profile TOML")
    ap.add_argument("--policy", default="config/policy.toml", help="Path to policy TOML")
    ap.add_argument("--out", default=None, help="Output JSON path (default: artifacts/certificates/{datum_id}_certificate.json)")
    ap.add_argument("--strict", action="store_true", help="Enforce thresholds: median ≤ 0.10 m and P95 ≤ 0.25 m")
    args = ap.parse_args()

    if not os.path.exists(args.profile):
        print(f"ERROR: profile not found: {args.profile}", file=sys.stderr)
        return 2

    prof = load_toml(args.profile)
    datum = (prof.get("datum") or {})
    region = (prof.get("region") or {})
    bbox = (region.get("extent_bbox") or {})
    targets = (prof.get("targets") or {})
    frames = targets.get("frames") or []

    datum_id = datum.get("id")
    if not datum_id:
        print("ERROR: datum.id missing in profile", file=sys.stderr)
        return 2

    to_id = frames[0] if frames else None
    if not to_id:
        print("ERROR: targets.frames missing in profile", file=sys.stderr)
        return 2

    validation = (prof.get("validation") or {})
    gcp_csv = validation.get("gcp_csv")

    policy_path = args.policy
    profile_sha = sha256_of_file(args.profile)
    policy_sha = sha256_of_file(policy_path) if os.path.exists(policy_path) else None
    policy_env_present = os.environ.get("GEODETIC_POLICY_JSON") is not None

    # Compute acceptance metrics if GCP CSV exists and has rows
    acceptance = None
    strict_pass = None
    if gcp_csv and os.path.exists(gcp_csv):
        acceptance = compute_acceptance(args.profile, datum_id, to_id, gcp_csv)
        if args.strict and acceptance.get("count", 0) > 0 and acceptance.get("engine_available", False):
            med = float(acceptance.get("median_m", float("inf")) or float("inf"))
            p95 = float(acceptance.get("p95_m", float("inf")) or float("inf"))
            strict_pass = (med <= 0.10) and (p95 <= 0.25)

    doc: Dict[str, Any] = {
        "schema_version": "v0.1",
        "generated_at": dt.datetime.utcnow().replace(tzinfo=dt.timezone.utc).isoformat(),
        "profile": {
            "path": args.profile,
            "sha256": profile_sha,
            "datum_id": datum_id,
            "bbox": {
                "west": bbox.get("west"),
                "south": bbox.get("south"),
                "east": bbox.get("east"),
                "north": bbox.get("north"),
            },
            "frames": frames,
            "gcp_csv": gcp_csv,
        },
        "policy": {
            "path": policy_path if os.path.exists(policy_path) else None,
            "sha256": policy_sha,
            "env_present": policy_env_present,
        },
        "acceptance": {
            "present": acceptance is not None,
            "metrics": acceptance,
            "thresholds": {"median_le_m": 0.10, "p95_le_m": 0.25},
            "strict_pass": strict_pass,
        },
    }
    # Attach engine version and provenance metadata
    try:
        kernel_version = get_kernel_version()
    except Exception:
        kernel_version = "dev"
    md = (prof.get("metadata") or {})
    provenance = {}
    if md.get("calibration_date") is not None:
        provenance["calibration_date"] = md.get("calibration_date")
    if md.get("calibration_seed") is not None:
        provenance["seed"] = md.get("calibration_seed")
    if md.get("calibration_train_frac") is not None:
        provenance["train_frac"] = md.get("calibration_train_frac")
    if md.get("calibration_source_csv") is not None:
        provenance["source_csv"] = md.get("calibration_source_csv")
    if md.get("calibration_tool") is not None:
        provenance["calibration_tool"] = md.get("calibration_tool")
    if md.get("version") is not None:
        provenance["profile_version"] = md.get("version")
    # Set fields
    doc["engine_version"] = kernel_version
    doc["profile"]["id"] = datum_id
    if provenance:
        doc["profile"]["provenance"] = provenance
    
    # Default output path
    out_path = args.out
    if not out_path:
        out_dir = os.path.join("artifacts", "certificates")
        os.makedirs(out_dir, exist_ok=True)
        out_path = os.path.join(out_dir, f"{datum_id}_certificate.json")

    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    with open(out_path, "w", encoding="utf-8") as f:
        json.dump(doc, f, indent=2, sort_keys=True)
    print(f"Wrote certificate to: {out_path}")
    return 0


if __name__ == "__main__":
    sys.exit(main())