#!/usr/bin/env python3
"""
Calibrate 7-parameter Helmert transform from Ground Control Points (GCPs)

This script estimates Bursa–Wolf small-angle parameters (dx, dy, dz in meters;
rx, ry, rz in arc-seconds; scale in ppm) by least squares, using geodetic
coordinate pairs (old_datum -> new_datum). It reads a profile TOML to obtain
the source datum ellipsoid (semi-major axis and flattening), and a GCP CSV to
obtain paired coordinates.

CSV schema (header):
old_lat,old_lon,old_h,new_lat,new_lon,new_h,frame_id,epoch,source_id,source_accuracy_m,point_id

Notes
- Target (new) datum is assumed WGS84 by default (for geodetic->ECEF conversion).
- The profile is used for the source (old) datum ellipsoid parameters.
- Outputs a TOML snippet for the [helmert] section (no file mutation by default).
- Requires numpy and tomli (install: pip install numpy tomli)

Usage
    python tools/calibrate_helmert.py \
        --profile profiles/nad27_ucsc.toml \
        --gcp tests/data/gcps_nad27_ucsc.csv \
        --train-frac 0.7 \
        --seed 42 \
        --print-toml

Optionally, write parameters back to the profile in place with --write (uses tomli_w).
"""

import argparse
import csv
import math
import os
import random
import sys
from dataclasses import dataclass
from typing import List, Tuple, Optional

try:
    import numpy as np
except Exception as e:
    print("ERROR: numpy is required. Install with: pip install numpy", file=sys.stderr)
    raise

try:
    import tomli  # Python 3.11+: tomllib
except Exception as e:
    print("ERROR: tomli is required. Install with: pip install tomli", file=sys.stderr)
    raise


@dataclass
class Ellipsoid:
    a: float  # semi-major axis (meters)
    f: float  # flattening (unitless)


WGS84 = Ellipsoid(a=6378137.0, f=1.0 / 298.257223563)


def geodetic_to_ecef(ell: Ellipsoid, lat_deg: float, lon_deg: float, h_m: float) -> Tuple[float, float, float]:
    lat = math.radians(lat_deg)
    lon = math.radians(lon_deg)
    e2 = ell.f * (2.0 - ell.f)
    sin_lat = math.sin(lat)
    cos_lat = math.cos(lat)
    cos_lon = math.cos(lon)
    sin_lon = math.sin(lon)
    N = ell.a / math.sqrt(1.0 - e2 * sin_lat * sin_lat)
    x = (N + h_m) * cos_lat * cos_lon
    y = (N + h_m) * cos_lat * sin_lon
    z = (N * (1.0 - e2) + h_m) * sin_lat
    return x, y, z


def read_profile(path: str) -> dict:
    with open(path, "rb") as f:
        return tomli.load(f)


def read_gcps(path: str) -> List[dict]:
    rows: List[dict] = []
    with open(path, newline="") as fh:
        r = csv.DictReader(fh)
        for row in r:
            try:
                # Validate essential fields by accessing them
                _ = float(row["old_lat"])
                _ = float(row["old_lon"])
                _ = float(row.get("old_h", 0.0) or 0.0)
                _ = float(row["new_lat"])
                _ = float(row["new_lon"])
                _ = float(row.get("new_h", 0.0) or 0.0)
                rows.append(row)
            except Exception:
                # Skip malformed rows
                continue
    return rows


def split_train_test(rows: List[dict], train_frac: float, seed: Optional[int]) -> Tuple[List[dict], List[dict]]:
    if seed is not None:
        random.seed(seed)
    rows = rows.copy()
    random.shuffle(rows)
    n = len(rows)
    k = max(3, int(n * train_frac))
    return rows[:k], rows[k:]


def solve_helmert_bursa_wolf(
    src_ecef: np.ndarray,
    dst_ecef: np.ndarray,
    sigma_m: Optional[np.ndarray] = None,
) -> Tuple[np.ndarray, np.ndarray]:
    """
    Solve for x = [dx, dy, dz, rx(rad), ry(rad), rz(rad), s(unitless)]^T
    using linearized Bursa–Wolf small-angle model:

        dX = dx + s*x - rz*y + ry*z
        dY = dy + rz*x + s*y - rx*z
        dZ = dz - ry*x + rx*y + s*z

    where (x, y, z) are source ECEF coordinates, and dX = X2 - X1, etc.

    Returns (x_hat, residuals_vector)
    """
    n = src_ecef.shape[0]
    if n < 3:
        raise ValueError("Need at least 3 GCPs to solve the 7-parameter Helmert")

    x1 = src_ecef[:, 0]
    y1 = src_ecef[:, 1]
    z1 = src_ecef[:, 2]
    dx = dst_ecef[:, 0] - x1
    dy = dst_ecef[:, 1] - y1
    dz = dst_ecef[:, 2] - z1

    # Build design matrix A (3n x 7) and observation vector b (3n)
    A = np.zeros((3 * n, 7), dtype=float)
    b = np.zeros((3 * n,), dtype=float)

    # Row blocks
    # dX row: [1, 0, 0, 0,  z, -y,  x]
    A[0::3, 0] = 1.0
    A[0::3, 4] = z1
    A[0::3, 5] = -y1
    A[0::3, 6] = x1
    b[0::3] = dx

    # dY row: [0, 1, 0, -z, 0,  x,  y]
    A[1::3, 1] = 1.0
    A[1::3, 3] = -z1
    A[1::3, 5] = x1
    A[1::3, 6] = y1
    b[1::3] = dy

    # dZ row: [0, 0, 1,  y, -x, 0,  z]
    A[2::3, 2] = 1.0
    A[2::3, 3] = y1
    A[2::3, 4] = -x1
    A[2::3, 6] = z1
    b[2::3] = dz

    if sigma_m is not None:
        # Weight per point replicated for its 3 rows (assume isotropic)
        w = (1.0 / np.maximum(sigma_m, 1e-6) ** 2.0).astype(float)
        W = np.repeat(w, 3)
        # Normal equations with weights
        Aw = A * W[:, None]
        ATA = A.T @ Aw
        ATb = A.T @ (W * b)
    else:
        ATA = A.T @ A
        ATb = A.T @ b

    try:
        x_hat = np.linalg.solve(ATA, ATb)
    except np.linalg.LinAlgError:
        # Fall back to least squares
        x_hat, *_ = np.linalg.lstsq(ATA, ATb, rcond=None)

    # Residuals (unweighted)
    res = A @ x_hat - b
    return x_hat, res


def compute_stats(residuals: np.ndarray) -> dict:
    # residuals is length 3n vector (meters in ECEF diffs)
    # Report RMS per-component and overall RMS
    n3 = residuals.shape[0]
    if n3 == 0:
        return {"rms_overall_m": float("nan")}
    rms_overall = math.sqrt(float(np.mean(residuals ** 2.0)))
    return {"rms_overall_m": rms_overall}


def run_calibration(profile_path: str, gcp_path: str, train_frac: float, seed: Optional[int]) -> dict:
    prof = read_profile(profile_path)
    datum = prof.get("datum") or {}
    a = float(datum.get("ellipsoid_semi_major_m"))
    f = float(datum.get("flattening"))
    src_ell = Ellipsoid(a=a, f=f)

    rows = read_gcps(gcp_path)
    if not rows:
        raise RuntimeError(f"No GCP rows found in: {gcp_path}")

    train, test = split_train_test(rows, train_frac=train_frac, seed=seed)

    def rows_to_ecef(rows_subset: List[dict]) -> Tuple[np.ndarray, np.ndarray, np.ndarray]:
        src_ecef_list: List[Tuple[float, float, float]] = []
        dst_ecef_list: List[Tuple[float, float, float]] = []
        sigma_list: List[float] = []
        for r in rows_subset:
            old_lat = float(r["old_lat"])
            old_lon = float(r["old_lon"])
            old_h = float(r.get("old_h", 0.0) or 0.0)
            new_lat = float(r["new_lat"])
            new_lon = float(r["new_lon"])
            new_h = float(r.get("new_h", 0.0) or 0.0)
            x1, y1, z1 = geodetic_to_ecef(src_ell, old_lat, old_lon, old_h)
            x2, y2, z2 = geodetic_to_ecef(WGS84, new_lat, new_lon, new_h)
            src_ecef_list.append((x1, y1, z1))
            dst_ecef_list.append((x2, y2, z2))
            sig = float(r.get("source_accuracy_m", 1.0) or 1.0)
            sigma_list.append(sig)
        return (
            np.asarray(src_ecef_list, dtype=float),
            np.asarray(dst_ecef_list, dtype=float),
            np.asarray(sigma_list, dtype=float),
        )

    src_train, dst_train, sigma_train = rows_to_ecef(train)
    x_hat, res_train = solve_helmert_bursa_wolf(src_train, dst_train, sigma_m=sigma_train)
    stats_train = compute_stats(res_train)

    # Evaluate on test set if present
    test_stats = {}
    if test:
        src_test, dst_test, sigma_test = rows_to_ecef(test)
        # Apply model to test set residuals: r = A x_hat - b
        n = src_test.shape[0]
        x1 = src_test[:, 0]
        y1 = src_test[:, 1]
        z1 = src_test[:, 2]
        dx = dst_test[:, 0] - x1
        dy = dst_test[:, 1] - y1
        dz = dst_test[:, 2] - z1

        A = np.zeros((3 * n, 7), dtype=float)
        b = np.zeros((3 * n,), dtype=float)
        # dX
        A[0::3, 0] = 1.0
        A[0::3, 4] = z1
        A[0::3, 5] = -y1
        A[0::3, 6] = x1
        b[0::3] = dx
        # dY
        A[1::3, 1] = 1.0
        A[1::3, 3] = -z1
        A[1::3, 5] = x1
        A[1::3, 6] = y1
        b[1::3] = dy
        # dZ
        A[2::3, 2] = 1.0
        A[2::3, 3] = y1
        A[2::3, 4] = -x1
        A[2::3, 6] = z1
        b[2::3] = dz

        res_test = A @ x_hat - b
        test_stats = compute_stats(res_test)

    # Unpack parameters
    dx_m, dy_m, dz_m, rx_rad, ry_rad, rz_rad, s_unit = x_hat.tolist()
    rx_arcsec = math.degrees(rx_rad) * 3600.0
    ry_arcsec = math.degrees(ry_rad) * 3600.0
    rz_arcsec = math.degrees(rz_rad) * 3600.0
    scale_ppm = s_unit * 1.0e6

    result = {
        "dx_m": dx_m,
        "dy_m": dy_m,
        "dz_m": dz_m,
        "rx_arcsec": rx_arcsec,
        "ry_arcsec": ry_arcsec,
        "rz_arcsec": rz_arcsec,
        "scale_ppm": scale_ppm,
        "train_rms_overall_m": stats_train.get("rms_overall_m"),
        "test_rms_overall_m": test_stats.get("rms_overall_m"),
        "n_train": len(train),
        "n_test": len(test),
    }
    return result


def print_toml_snippet(params: dict) -> None:
    print("# Calibrated [helmert] parameters")
    print("[helmert]")
    print(f"dx_m = {params['dx_m']:.6f}")
    print(f"dy_m = {params['dy_m']:.6f}")
    print(f"dz_m = {params['dz_m']:.6f}")
    print(f"rx_arcsec = {params['rx_arcsec']:.9f}")
    print(f"ry_arcsec = {params['ry_arcsec']:.9f}")
    print(f"rz_arcsec = {params['rz_arcsec']:.9f}")
    print(f"scale_ppm = {params['scale_ppm']:.9f}")


def write_back_profile(profile_path: str, params: dict) -> None:
    try:
        import tomli_w  # type: ignore
    except Exception:
        print("ERROR: tomli_w is required for --write. pip install tomli_w", file=sys.stderr)
        sys.exit(3)

    prof = read_profile(profile_path)
    if "helmert" not in prof:
        prof["helmert"] = {}
    prof["helmert"]["dx_m"] = float(params["dx_m"])
    prof["helmert"]["dy_m"] = float(params["dy_m"])
    prof["helmert"]["dz_m"] = float(params["dz_m"])
    prof["helmert"]["rx_arcsec"] = float(params["rx_arcsec"])
    prof["helmert"]["ry_arcsec"] = float(params["ry_arcsec"])
    prof["helmert"]["rz_arcsec"] = float(params["rz_arcsec"])
    prof["helmert"]["scale_ppm"] = float(params["scale_ppm"])

    with open(profile_path, "wb") as f:
        tomli_w.dump(prof, f)
    print(f"Wrote calibrated [helmert] to {profile_path}")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--profile", required=True, help="Path to profile TOML")
    ap.add_argument("--gcp", default=None, help="Override GCP CSV; default is profile.validation.gcp_csv")
    ap.add_argument("--train-frac", type=float, default=0.7, help="Training fraction (0..1)")
    ap.add_argument("--seed", type=int, default=None, help="Random seed for train/test split")
    ap.add_argument("--print-toml", action="store_true", help="Print TOML [helmert] snippet")
    ap.add_argument("--write", action="store_true", help="Write calibrated parameters back into the profile")
    args = ap.parse_args()

    prof = read_profile(args.profile)
    gcp_csv = args.gcp or ((prof.get("validation") or {}).get("gcp_csv"))
    if not gcp_csv or not os.path.exists(gcp_csv):
        print(f"ERROR: GCP CSV not found: {gcp_csv}", file=sys.stderr)
        return 2

    params = run_calibration(args.profile, gcp_csv, args.train_frac, args.seed)

    print(f"Calibrated parameters (train n={params['n_train']}, test n={params['n_test']}):")
    print(f"  dx_m={params['dx_m']:.6f}, dy_m={params['dy_m']:.6f}, dz_m={params['dz_m']:.6f}")
    print(f"  rx_arcsec={params['rx_arcsec']:.9f}, ry_arcsec={params['ry_arcsec']:.9f}, rz_arcsec={params['rz_arcsec']:.9f}")
    print(f"  scale_ppm={params['scale_ppm']:.9f}")
    print(f"  train_rms_overall_m={params['train_rms_overall_m']!r}, test_rms_overall_m={params['test_rms_overall_m']!r}")

    if args.print_toml:
        print()
        print_toml_snippet(params)

    if args.write:
        write_back_profile(args.profile, params)

    return 0


if __name__ == "__main__":
    sys.exit(main())