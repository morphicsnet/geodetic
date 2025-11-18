#!/usr/bin/env python3
"""
Ingest NGS datasheets placed locally and produce normalized CSV of GCPs.
Schema: old_lat,old_lon,old_h,new_lat,new_lon,new_h,frame_id,epoch,source_id,source_accuracy_m,point_id,capture_date,method,remarks

Usage:
  python tools/ingest_ngs_gcps.py --datasheets external/ngs_ucsc --output tests/data/gcps_nad27_ucsc.csv
"""
import argparse
import csv
import os
import re
import sys
from dataclasses import dataclass, field
from typing import List, Optional, Tuple, Dict
from datetime import datetime

DFLT_BBOX = (-122.31, 36.75, -121.81, 37.25)  # west, south, east, north

# Regex patterns
PID_RE = re.compile(r"\bPID[:\s]+([A-Z0-9]{2}\d{4})\b", re.I)
DESIGNATION_RE = re.compile(r"\bDESIGNATION(?:\s*[:=-])?\s*(.+)$", re.I)
STATE_COUNTY_RE = re.compile(r"\bSTATE/COUNTY(?:\s*[:=-])?\s*(.+)$", re.I)

# Coordinate system markers
MARK_NAD27 = re.compile(r"\bNAD\s*27\b", re.I)
MARK_WGS84 = re.compile(r"\bWGS\s*[-\s]*84\b", re.I)
MARK_NAD83 = re.compile(r"\bNAD\s*83\b", re.I)

# Lat/Lon matchers
COMBINED_RE = re.compile(
    r"LAT(?:ITUDE)?\s*[:=]?\s*(\d{1,3})\D+(\d{1,2})\D+(\d{1,2}(?:\.\d*)?)\s*\(?([NS])\)?"
    r".{0,40}LO(?:N|NG)(?:GITUDE)?\s*[:=]?\s*(\d{1,3})\D+(\d{1,2})\D+(\d{1,2}(?:\.\d*)?)\s*\(?([EW])\)?",
    re.I,
)
LAT_RE = re.compile(
    r"LAT(?:ITUDE)?\s*[:=]?\s*(\d{1,3})\D+(\d{1,2})\D+(\d{1,2}(?:\.\d*)?)\s*\(?([NS])\)?",
    re.I,
)
LON_RE = re.compile(
    r"LO(?:N|NG)(?:GITUDE)?\s*[:=]?\s*(\d{1,3})\D+(\d{1,2})\D+(\d{1,2}(?:\.\d*)?)\s*\(?([EW])\)?",
    re.I,
)
# Rare decimal representation fallback: "LAT 36.98765(N) LONG 122.12345(W)"
DEC_LAT_RE = re.compile(r"LAT(?:ITUDE)?\s*[:=]?\s*([-+]?\d{1,3}(?:\.\d+)?)\s*\(?([NS])\)?", re.I)
DEC_LON_RE = re.compile(r"LO(?:N|NG)(?:GITUDE)?\s*[:=]?\s*([-+]?\d{1,3}(?:\.\d+)?)\s*\(?([EW])\)?", re.I)

ACCURACY_RE = re.compile(
    r"(?:Positional\s+Accuracy|POSITIONAL\s+ACCURACY|POS-Order)[^0-9]*(\d+(?:\.\d+)?)\s*(m|meter|meters|cm|mm)\b",
    re.I,
)
ACCURACY_PARENS_RE = re.compile(r"\((\d+(?:\.\d+)?)\s*(m|meter|meters|cm|mm)\)", re.I)

ORTHO_HEIGHT_RE = re.compile(
    r"(?:ORTHOMETRIC|ORTHO)\s+HEIGHT[^0-9\-]*([-+]?\d+(?:\.\d+)?)\s*(m|meter|meters|ft|feet|foot)\b",
    re.I,
)

METHOD_FLAGS = [
    ("HARN", re.compile(r"\bHARN\b", re.I)),
    ("ADJUSTED", re.compile(r"\bADJUSTED\b", re.I)),
    ("SCALED", re.compile(r"\bSCALED\b", re.I)),
]


@dataclass
class Station:
    point_id: str
    designation: Optional[str] = None
    old_lat: Optional[float] = None
    old_lon: Optional[float] = None
    old_h: float = 0.0
    new_lat: Optional[float] = None
    new_lon: Optional[float] = None
    new_h: float = 0.0
    source_accuracy_m: Optional[float] = None
    capture_date: Optional[str] = None  # ISO "YYYY" or "YYYY-MM-DD"
    method: Optional[str] = None
    remarks: List[str] = field(default_factory=list)

    def as_csv_row(self, frame_id: str, epoch: float) -> List[str]:
        def fmt(x: Optional[float]) -> str:
            return "" if x is None else f"{x:.10f}"

        return [
            fmt(self.old_lat),
            fmt(self.old_lon),
            f"{self.old_h:.3f}",
            fmt(self.new_lat),
            fmt(self.new_lon),
            f"{self.new_h:.3f}",
            frame_id,
            f"{epoch:.1f}",
            "NGS Datasheet",
            "" if self.source_accuracy_m is None else f"{self.source_accuracy_m:.3f}",
            self.point_id,
            self.capture_date or "",
            self.method or "",
            "; ".join(self.remarks),
        ]


def dms_to_decimal(deg: int, minute: int, sec: float, hemi: str) -> float:
    v = float(deg) + float(minute) / 60.0 + float(sec) / 3600.0
    hemi = hemi.upper()
    if hemi in ("S", "W"):
        v = -v
    return v


def _extract_dms_pair(text: str) -> Optional[Tuple[float, float]]:
    m = COMBINED_RE.search(text)
    if m:
        lat = dms_to_decimal(int(m.group(1)), int(m.group(2)), float(m.group(3)), m.group(4))
        lon = dms_to_decimal(int(m.group(5)), int(m.group(6)), float(m.group(7)), m.group(8))
        return lat, lon
    return None

def _extract_dms_separate(lines: List[str], start: int) -> Tuple[Optional[float], Optional[float]]:
    lat: Optional[float] = None
    lon: Optional[float] = None
    for j in range(start, min(start + 3, len(lines))):
        line = lines[j]
        mlat = LAT_RE.search(line) or DEC_LAT_RE.search(line)
        if mlat:
            if len(mlat.groups()) == 4:
                lat = dms_to_decimal(int(mlat.group(1)), int(mlat.group(2)), float(mlat.group(3)), mlat.group(4))
            else:
                # decimal variant
                val = float(mlat.group(1))
                hemi = mlat.group(2).upper()
                lat = -abs(val) if hemi == "S" else abs(val)
        mlon = LON_RE.search(line) or DEC_LON_RE.search(line)
        if mlon:
            if len(mlon.groups()) == 4:
                lon = dms_to_decimal(int(mlon.group(1)), int(mlon.group(2)), float(mlon.group(3)), mlon.group(4))
            else:
                val = float(mlon.group(1))
                hemi = mlon.group(2).upper()
                lon = -abs(val) if hemi == "W" else abs(val)
    return lat, lon

def extract_coords_for_system(lines: List[str], marker: re.Pattern) -> Tuple[Optional[float], Optional[float]]:
    # Scan lines; when marker found, attempt combined on same line and next few lines; else separate
    for i, line in enumerate(lines):
        if not marker.search(line):
            continue
        # try combined on this and next two lines (concatenate context)
        context = line
        if i + 1 < len(lines):
            context += " " + lines[i + 1]
        if i + 2 < len(lines):
            context += " " + lines[i + 2]
        pair = _extract_dms_pair(context)
        if pair:
            return pair
        # fallback: separate within next few lines
        lat, lon = _extract_dms_separate(lines, i)
        if lat is not None or lon is not None:
            return lat, lon
    return None, None

def extract_accuracy_m(text: str) -> Optional[float]:
    m = ACCURACY_RE.search(text)
    if not m:
        m = ACCURACY_PARENS_RE.search(text)
    if m:
        val = float(m.group(1))
        unit = m.group(2).lower()
        if unit.startswith("cm"):
            return val / 100.0
        if unit.startswith("mm"):
            return val / 1000.0
        # assume meters
        return val
    return None

def extract_ortho_height_m(text: str) -> Optional[float]:
    m = ORTHO_HEIGHT_RE.search(text)
    if m:
        val = float(m.group(1))
        unit = m.group(2).lower()
        if unit in ("ft", "feet", "foot"):
            return val * 0.3048
        return val
    return None

def find_pid(lines: List[str]) -> Optional[str]:
    for ln in lines[:20]:
        m = PID_RE.search(ln)
        if m:
            return m.group(1).upper()
    # secondary heuristic anywhere
    for ln in lines:
        m = PID_RE.search(ln)
        if m:
            return m.group(1).upper()
    return None

def find_designation(lines: List[str]) -> Optional[str]:
    for ln in lines:
        m = DESIGNATION_RE.search(ln)
        if m:
            return m.group(1).strip()
    return None

def find_state_county(lines: List[str]) -> Optional[str]:
    for ln in lines:
        m = STATE_COUNTY_RE.search(ln)
        if m:
            return m.group(1).strip()
    return None

def infer_method(lines: List[str]) -> Optional[str]:
    for name, rx in METHOD_FLAGS:
        for ln in lines:
            if rx.search(ln):
                return name
    return None

def infer_capture_date(lines: List[str]) -> Optional[str]:
    # Look for 4-digit years and pick max
    years: List[int] = []
    for ln in lines:
        for m in re.finditer(r"\b(19\d{2}|20\d{2})\b", ln):
            try:
                years.append(int(m.group(1)))
            except ValueError:
                pass
    if years:
        return f"{max(years):04d}"
    return None

def within_bbox(lat: Optional[float], lon: Optional[float], bbox: Tuple[float, float, float, float]) -> bool:
    if lat is None or lon is None:
        return False
    west, south, east, north = bbox
    return (south <= lat <= north) and (west <= lon <= east)

def sanitize_num(x: Optional[float], lo: float, hi: float) -> Optional[float]:
    if x is None:
        return None
    if not (lo <= x <= hi):
        return None
    return x

def process_datasheet(path: str, frame_id: str, epoch: float, bbox: Tuple[float, float, float, float]) -> Optional[Station]:
    try:
        with open(path, "r", encoding="utf-8", errors="ignore") as f:
            lines = [ln.rstrip("\n") for ln in f]
    except Exception as e:
        print(f"WARNING: failed to read {path}: {e}", file=sys.stderr)
        return None

    pid = find_pid(lines)
    designation = find_designation(lines)
    if not pid and designation:
        # synthesize pseudo-id from designation
        pid = re.sub(r"[^A-Z0-9]+", "_", designation.upper())
        pid = pid[:24]
    if not pid:
        print(f"WARNING: {os.path.basename(path)}: no PID/DESIGNATION; skipping", file=sys.stderr)
        return None

    # Extract coords: NAD27 old, WGS84 else NAD83 modern
    old_lat, old_lon = extract_coords_for_system(lines, MARK_NAD27)
    new_lat, new_lon = extract_coords_for_system(lines, MARK_WGS84)
    remarks: List[str] = []
    if (new_lat is None or new_lon is None):
        new_lat, new_lon = extract_coords_for_system(lines, MARK_NAD83)
        if new_lat is not None and new_lon is not None:
            remarks.append("modern from NAD83; treated as WGS84 with 0 shift (placeholder)")

    # heights (optional)
    heights_joined = " ".join(lines[:150])
    new_h = extract_ortho_height_m(heights_joined) or 0.0
    old_h = 0.0

    # accuracy optional
    acc = extract_accuracy_m(heights_joined)

    # method/date
    method = infer_method(lines)
    capture_date = infer_capture_date(lines)

    # state/county into remarks
    sc = find_state_county(lines)
    if sc:
        remarks.append(f"STATE/COUNTY={sc}")
    if designation:
        remarks.append(f"DESIGNATION={designation}")
    remarks.append(f"PID={pid}")

    # numeric sanitation
    old_lat = sanitize_num(old_lat, -90.0, 90.0)
    old_lon = sanitize_num(old_lon, -180.0, 180.0)
    new_lat = sanitize_num(new_lat, -90.0, 90.0)
    new_lon = sanitize_num(new_lon, -180.0, 180.0)

    # bbox filter: include if either old or new inside
    in_bbox = within_bbox(old_lat, old_lon, bbox) or within_bbox(new_lat, new_lon, bbox)
    if not in_bbox:
        return None

    st = Station(
        point_id=pid,
        designation=designation,
        old_lat=old_lat,
        old_lon=old_lon,
        old_h=old_h,
        new_lat=new_lat,
        new_lon=new_lon,
        new_h=new_h,
        source_accuracy_m=acc,
        capture_date=capture_date,
        method=method,
        remarks=remarks,
    )
    return st

def write_csv(path: str, rows: List[Station], frame_id: str, epoch: float) -> int:
    os.makedirs(os.path.dirname(path), exist_ok=True)
    header = ["old_lat","old_lon","old_h","new_lat","new_lon","new_h","frame_id","epoch","source_id","source_accuracy_m","point_id","capture_date","method","remarks"]
    # deterministic order
    rows_sorted = sorted(rows, key=lambda st: st.point_id)
    with open(path, "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(header)
        for st in rows_sorted:
            w.writerow(st.as_csv_row(frame_id, epoch))
    return len(rows_sorted)

def parse_bbox_arg(s: str) -> Tuple[float, float, float, float]:
    parts = [p.strip() for p in s.split(",")]
    if len(parts) != 4:
        raise argparse.ArgumentTypeError("bbox must be 'west,south,east,north'")
    west, south, east, north = map(float, parts)
    if not (-180 <= west <= 180 and -180 <= east <= 180 and -90 <= south <= 90 and -90 <= north <= 90):
        raise argparse.ArgumentTypeError("bbox values out of range")
    if not (west < east and south < north):
        raise argparse.ArgumentTypeError("bbox requires west<east and south<north")
    return (west, south, east, north)

def main(argv: Optional[List[str]] = None) -> int:
    p = argparse.ArgumentParser(description="Ingest local NGS datasheets and emit normalized CSV")
    p.add_argument("--datasheets", required=True, help="Directory containing NGS datasheet .txt files")
    p.add_argument("--bbox", default="{}, {}, {}, {}".format(*DFLT_BBOX), help="west,south,east,north")
    p.add_argument("--output", default="tests/data/gcps_nad27_ucsc.csv", help="Output CSV path")
    p.add_argument("--target_frame", default="WGS84_G2139", help="Target frame_id to label in CSV")
    p.add_argument("--epoch", type=float, default=2020.0, help="Epoch to label in CSV (float)")
    args = p.parse_args(argv)

    bbox = parse_bbox_arg(args.bbox)

    if not os.path.isdir(args.datasheets):
        print(f"ERROR: --datasheets directory not found: {args.datasheets}", file=sys.stderr)
        return 2

    files = [os.path.join(args.datasheets, fn) for fn in os.listdir(args.datasheets) if fn.lower().endswith((".txt",".dat",".datasheet",".ds"))]
    files.sort()

    total_files = len(files)
    parsed: List[Station] = []
    skipped_bbox = 0
    skipped_no_coords = 0

    for fp in files:
        st = process_datasheet(fp, args.target_frame, args.epoch, bbox)
        if st is None:
            # Determine reason
            # If file has NAD27 marker or modern marker? we already dedup; can't easily say; we count generic
            skipped_no_coords += 1
            continue
        parsed.append(st)

    # Deduplicate by point_id keep most recent capture_date if available
    dedup: Dict[str, Station] = {}
    for st in parsed:
        key = st.point_id
        prev = dedup.get(key)
        if prev is None:
            dedup[key] = st
            continue
        def year_or_zero(s: Optional[str]) -> int:
            if not s:
                return 0
            try:
                return int(s[:4])
            except Exception:
                return 0
        if year_or_zero(st.capture_date) >= year_or_zero(prev.capture_date):
            dedup[key] = st

    final_rows = list(dedup.values())

    # If row lacks either old or new coordinates, still include if the other exists, per spec we did filter earlier; ensure numbers are present at least for one pair
    final_rows = [r for r in final_rows if (r.old_lat is not None and r.old_lon is not None) or (r.new_lat is not None and r.new_lon is not None)]

    n_written = write_csv(args.output, final_rows, args.target_frame, args.epoch)

    print(f"[ingest] files_seen={total_files} parsed={len(parsed)} deduped={len(final_rows)} written={n_written} output={args.output}")
    return 0

if __name__ == "__main__":
    sys.exit(main())