#!/usr/bin/env python3
"""
Smoke test for Universal Geodetic Kernel Python bindings (v0.1 scaffolding)

Prereqs:
  - Install maturin and build the extension locally:
        pipx install maturin  # or pip install maturin
        maturin develop -m python/pyproject.toml

Run:
    python tests/python/smoke.py \
        --profile profiles/nad27_ucsc.toml \
        --from-id NAD27_UCSC \
        --to-id WGS84_G2139
"""

import argparse
import sys
import os

def main() -> int:
    try:
        from geodetic import GeodeticRegistry, Geodetic  # type: ignore
    except Exception as e:
        print("ERROR: Failed to import geodetic Python extension. Have you run:")
        print("  maturin develop -m python/pyproject.toml")
        print(f"Details: {e}")
        return 2

    parser = argparse.ArgumentParser()
    parser.add_argument("--profile", default="profiles/nad27_ucsc.toml")
    parser.add_argument("--from-id", default="NAD27_UCSC")
    parser.add_argument("--to-id", default="WGS84_G2139")
    args = parser.parse_args()

    if not os.path.exists(args.profile):
        print(f"ERROR: Profile not found: {args.profile}")
        return 3

    reg = GeodeticRegistry()
    pid = reg.load_profile(args.profile)
    print(f"Loaded profile datum id: {pid}")

    tf = reg.get_transform(args.from_id, args.to_id)
    print(f"Transform: {tf.from_crs()} -> {tf.to_crs()} (max_error={tf.max_error():.3f} m)")

    p_old = Geodetic(37.0000, -122.0600, 0.0, args.from_id)
    p_new = tf.forward(p_old)
    print(f"Forward result: lat={p_new.lat:.8f}, lon={p_new.lon:.8f}, h={p_new.h:.3f}, crs={p_new.crs}")

    # Identity-like mapping in scaffolding; verify CRS re-tag behavior
    if p_new.crs != args.to_id:
        print("ERROR: expected CRS retag to destination in scaffolding build")
        return 4

    print("Smoke test OK")
    return 0


if __name__ == "__main__":
    sys.exit(main())