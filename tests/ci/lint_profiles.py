#!/usr/bin/env python3
"""
Lint: profile and policy sanity checks for Universal Geodetic Kernel

Validations (fail on error):
- profiles/nad27_ucsc.toml
  - datum.id is a non-empty UPPER_SNAKE_CASE string
  - ellipsoid_semi_major_m in (6_000_000, 7_000_000)
  - flattening in (0, 1) and < 0.01
  - region.extent_bbox present, numeric, with:
      west < east, south < north,
      west/east in [-180, 180], south/north in [-90, 90]
  - targets.frames is non-empty and subset of policy.permitted_frames (if present)
  - helmert block contains all 7 parameters (dx,dy,dz, rx,ry,rz, scale_ppm)
  - validation.gcp_csv exists on disk

Notes:
- This is an additive lint; extend as needed for future profiles/policies.
"""

import argparse
import os
import re
import sys
from typing import Any, Dict, List, Optional

try:
    import tomli  # Python 3.11+: tomllib; CI uses Python 3.10
except ImportError as e:
    print("ERROR: tomli is required. Install via: pip install tomli", file=sys.stderr)
    raise


RE_ID = re.compile(r"^[A-Z0-9_]+$")


def load_toml(path: str) -> Dict[str, Any]:
    with open(path, "rb") as f:
        return tomli.load(f)


def err(errors: List[str], msg: str) -> None:
    errors.append(msg)


def warn(warnings: List[str], msg: str) -> None:
    warnings.append(msg)


def validate_bbox(bbox: Dict[str, Any], errors: List[str]) -> None:
    for key in ("west", "south", "east", "north"):
        if key not in bbox:
            err(errors, f"region.extent_bbox.{key} missing")
            return
        if not isinstance(bbox[key], (int, float)):
            err(errors, f"region.extent_bbox.{key} must be numeric")
            return

    west = float(bbox["west"])
    south = float(bbox["south"])
    east = float(bbox["east"])
    north = float(bbox["north"])

    if not (-180.0 <= west <= 180.0):
        err(errors, f"bbox.west out of range [-180, 180]: {west}")
    if not (-180.0 <= east <= 180.0):
        err(errors, f"bbox.east out of range [-180, 180]: {east}")
    if not (-90.0 <= south <= 90.0):
        err(errors, f"bbox.south out of range [-90, 90]: {south}")
    if not (-90.0 <= north <= 90.0):
        err(errors, f"bbox.north out of range [-90, 90]: {north}")

    if not (west < east):
        err(errors, f"bbox requires west < east (got west={west}, east={east})")
    if not (south < north):
        err(errors, f"bbox requires south < north (got south={south}, north={north})")


def get_policy_permitted_frames(policy_data: Dict[str, Any]) -> Optional[List[str]]:
    # Expected location per config/policy.toml: [policy] permitted_frames = [...]
    pol = policy_data.get("policy")
    if not isinstance(pol, dict):
        return None
    pf = pol.get("permitted_frames")
    if isinstance(pf, list) and all(isinstance(x, str) for x in pf):
        return pf
    return None


def validate_profile(profile_path: str, policy_path: str) -> int:
    errors: List[str] = []
    warnings: List[str] = []

    # Load TOMLs
    try:
        prof = load_toml(profile_path)
    except Exception as e:
        print(f"ERROR: Failed to parse TOML: {profile_path}: {e}", file=sys.stderr)
        return 2

    try:
        pol = load_toml(policy_path)
    except Exception as e:
        print(f"WARNING: Failed to parse policy TOML: {policy_path}: {e}", file=sys.stderr)
        pol = {}

    permitted = get_policy_permitted_frames(pol)

    # datum section
    datum = prof.get("datum")
    if not isinstance(datum, dict):
        err(errors, "Missing or invalid [datum] section")
    else:
        did = datum.get("id")
        if not isinstance(did, str) or not did:
            err(errors, "datum.id must be a non-empty string")
        elif not RE_ID.match(did):
            err(errors, f"datum.id must match ^[A-Z0-9_]+$ (got {did!r})")

        a = datum.get("ellipsoid_semi_major_m")
        f = datum.get("flattening")
        if not isinstance(a, (int, float)):
            err(errors, "datum.ellipsoid_semi_major_m must be numeric")
        else:
            a = float(a)
            if not (6_000_000.0 < a < 7_000_000.0):
                err(errors, f"ellipsoid_semi_major_m unrealistic: {a} (expected (6.0e6, 7.0e6))")
        if not isinstance(f, (int, float)):
            err(errors, "datum.flattening must be numeric")
        else:
            f = float(f)
            if not (0.0 < f < 1.0):
                err(errors, f"flattening must be in (0,1): {f}")
            elif not (f < 0.01):
                err(errors, f"flattening unusually large (>= 0.01): {f}")

    # bbox validation
    region = prof.get("region")
    if not isinstance(region, dict):
        err(errors, "Missing or invalid [region] section")
    else:
        bbox = region.get("extent_bbox")
        if not isinstance(bbox, dict):
            err(errors, "region.extent_bbox must be a table")
        else:
            validate_bbox(bbox, errors)

    # targets frames subset of policy permitted frames
    targets = prof.get("targets")
    if not isinstance(targets, dict):
        err(errors, "Missing or invalid [targets] section")
    else:
        frames = targets.get("frames")
        if not (isinstance(frames, list) and frames and all(isinstance(x, str) for x in frames)):
            err(errors, "targets.frames must be a non-empty list of strings")
        elif permitted is not None:
            extra = [f for f in frames if f not in permitted]
            if extra:
                err(errors, f"targets.frames contains frames not permitted by policy: {extra}; policy={permitted}")

    # helmert parameters present
    helm = prof.get("helmert")
    helm_keys = ("dx_m", "dy_m", "dz_m", "rx_arcsec", "ry_arcsec", "rz_arcsec", "scale_ppm")
    if not isinstance(helm, dict):
        err(errors, "Missing or invalid [helmert] section")
    else:
        missing = [k for k in helm_keys if k not in helm]
        if missing:
            err(errors, f"[helmert] missing keys: {missing}")
        else:
            # sanity: numeric types
            for k in helm_keys:
                v = helm.get(k)
                if not isinstance(v, (int, float)):
                    err(errors, f"[helmert].{k} must be numeric")

    # validation.gcp_csv exists
    validation = prof.get("validation", {})
    if not isinstance(validation, dict):
        warn(warnings, "Missing [validation] section (ok in early drafts)")
    else:
        gcp_csv = validation.get("gcp_csv")
        if isinstance(gcp_csv, str) and gcp_csv:
            if not os.path.exists(gcp_csv):
                err(errors, f"validation.gcp_csv not found on disk: {gcp_csv}")
        else:
            warn(warnings, "validation.gcp_csv not specified")

    # Report
    if warnings:
        for w in warnings:
            print(f"WARNING: {w}", file=sys.stderr)

    if errors:
        print("Profile lint FAILED:", file=sys.stderr)
        for e in errors:
            print(f"  - {e}", file=sys.stderr)
        return 1

    print("Profile lint OK")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--profile", default="profiles/nad27_ucsc.toml")
    parser.add_argument("--policy", default="config/policy.toml")
    args = parser.parse_args()

    return validate_profile(args.profile, args.policy)


if __name__ == "__main__":
    sys.exit(main())