"""
Universal Geodetic Kernel Python bindings (v0.1 scaffolding)

This package exposes a minimal analyst-facing API backed by the Rust runtime.
Core algorithms are identity-like placeholders until the verified kernel is integrated.

Usage:
    from geodetic import GeodeticRegistry, Geodetic

    reg = GeodeticRegistry()
    reg.load_profile("profiles/nad27_ucsc.toml")
    tf = reg.get_transform("NAD27_UCSC", "WGS84_G2139")

    p_old = Geodetic(37.0, -122.06, 0.0, "NAD27_UCSC")
    p_new = tf.forward(p_old)
    print(p_new.lat, p_new.lon, p_new.h, p_new.crs)
"""

from .geodetic_native import (  # type: ignore
    PyGeodetic as Geodetic,
    PyGeodeticRegistry as GeodeticRegistry,
    PyTransform as Transform,
    __version__,
)

__all__ = [
    "Geodetic",
    "GeodeticRegistry",
    "Transform",
    "__version__",
]