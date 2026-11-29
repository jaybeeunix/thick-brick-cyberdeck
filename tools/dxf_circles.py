#!/usr/bin/env python3
"""Extract CIRCLE entities from a DXF.

The hinge bolt pattern is unreadable off a raster render of the PDF, but the
DXF carries the same drawing as exact vectors. Circles are what we want: every
fastener hole is one, and its centre and radius are stored to full precision.

DXF is a flat tag stream of (group code, value) pairs. Inside an ENTITY of type
CIRCLE, group 10/20 are centre x/y and group 40 is the radius. That is all the
structure we need - no need for a real DXF library.

Usage: dxf_circles.py FILE.dxf [--cluster-radius R]
"""
import sys
from collections import defaultdict


def read_tags(path):
    # DXF may be latin-1; be permissive rather than fail on a stray byte.
    with open(path, "r", encoding="utf-8", errors="replace") as fh:
        lines = [ln.rstrip("\n").rstrip("\r") for ln in fh]
    # Tags are strictly paired: code line, then value line.
    for i in range(0, len(lines) - 1, 2):
        code = lines[i].strip()
        if not code.lstrip("-").isdigit():
            continue
        yield int(code), lines[i + 1].strip()


def circles(path):
    """CIRCLE and ARC entities.

    Holes are not always drawn as a full CIRCLE - a hole broken by a
    centreline or a section boundary is emitted as two ARCs sharing a centre.
    Both carry centre in 10/20 and radius in 40, so they parse identically;
    coincident arcs are merged afterwards.
    """
    out = []
    cur = None
    for code, val in read_tags(path):
        if code == 0:
            if cur and cur.get("r") is not None:
                out.append(cur)
            cur = ({"x": None, "y": None, "r": None, "kind": val}
                   if val in ("CIRCLE", "ARC") else None)
        elif cur is not None:
            try:
                f = float(val)
            except ValueError:
                continue
            if code == 10:
                cur["x"] = f
            elif code == 20:
                cur["y"] = f
            elif code == 40:
                cur["r"] = f
    if cur and cur.get("r") is not None:
        out.append(cur)
    cs = [c for c in out if None not in (c["x"], c["y"], c["r"])]

    # Merge arcs that describe the same hole.
    merged, seen = [], set()
    for c in cs:
        key = (round(c["x"], 3), round(c["y"], 3), round(c["r"], 3))
        if key in seen:
            continue
        seen.add(key)
        merged.append(c)
    return merged


def cluster(pts, gap):
    """Single-linkage grouping, to separate the drawing's several views."""
    groups = []
    for p in pts:
        hit = [g for g in groups
               if any(abs(p["x"] - q["x"]) < gap and abs(p["y"] - q["y"]) < gap
                      for q in g)]
        if not hit:
            groups.append([p])
        else:
            merged = [p] + [q for g in hit for q in g]
            groups = [g for g in groups if g not in hit] + [merged]
    return groups


def main():
    path = sys.argv[1]
    cs = circles(path)
    if not cs:
        print("no circles found")
        return

    holes = [c for c in cs if 1.5 <= c["r"] * 2 <= 6.0]
    print(f"{path}: {len(cs)} round features, {len(holes)} fastener-sized\n")

    for gi, g in enumerate(sorted(cluster(holes, 40.0),
                                  key=lambda g: -len(g)), 1):
        xs = [p["x"] for p in g]
        ys = [p["y"] for p in g]
        print(f"--- view {gi}: {len(g)} holes, "
              f"extent {max(xs)-min(xs):.2f} x {max(ys)-min(ys):.2f} mm")
        for p in sorted(g, key=lambda p: (round(p["y"], 2), round(p["x"], 2))):
            print(f"      D{p['r']*2:6.3f}  ({p['x']:9.3f}, {p['y']:9.3f})")
        # Colinear runs are what a bolt pattern looks like.
        for axis, other in (("y", "x"), ("x", "y")):
            rows = defaultdict(list)
            for p in g:
                rows[round(p[axis], 1)].append(p[other])
            for v, vals in sorted(rows.items()):
                if len(vals) >= 2:
                    vals.sort()
                    pitch = [round(b - a, 3) for a, b in zip(vals, vals[1:])]
                    print(f"      row {axis}={v:8.1f}: {len(vals)} holes, "
                          f"pitch {pitch}, span {max(vals)-min(vals):.3f}")
        print()


if __name__ == "__main__":
    main()
