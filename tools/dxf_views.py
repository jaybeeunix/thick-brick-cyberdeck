#!/usr/bin/env python3
"""Find the drawing views inside a DXF sheet, and the rectangles in them.

`dxf_circles.py` solved the hinge because a bolt pattern is circles. The
mainboard's open questions - where the expansion bays are, where the fan and
its exhaust sit, where the ports break the board edge - are RECTANGLES, and
they live on a sheet that also carries dimensions, leader lines, hatching and
a title block. So this does two jobs:

  1. cluster the geometry into views, so the plan view can be told apart from
     the sections and the title block;
  2. inside a view, find axis-aligned rectangles, which is what an opening or
     a component footprint looks like from above.

A view is identified by its extent: the PCB is 226.9 x 104.83 and nothing else
on the sheet is that shape, so once one view matches, its offset and scale fix
the transform into Framework's board coordinates for every other feature on it.

    python3 -I tools/dxf_views.py FILE.dxf                 # list views
    python3 -I tools/dxf_views.py FILE.dxf --view N        # rectangles in one
    python3 -I tools/dxf_views.py FILE.dxf --view N --origin X,Y --scale S
"""
import argparse
import math
from collections import defaultdict

TOL = 0.05          # mm, coordinate rounding for "same point"


def read_tags(path):
    with open(path, "r", encoding="utf-8", errors="replace") as fh:
        lines = [ln.rstrip("\n").rstrip("\r") for ln in fh]
    for i in range(0, len(lines) - 1, 2):
        code = lines[i].strip()
        if not code.lstrip("-").isdigit():
            continue
        yield int(code), lines[i + 1].strip()


def entities(path):
    """Segments as ((x0,y0),(x1,y1)), plus circles, with their layer.

    LINE carries 10/20 and 11/21. LWPOLYLINE carries a run of 10/20 pairs and
    a 70 bit for closure. ARC and CIRCLE are reduced to their bounding extent
    rather than tessellated - for finding openings their envelope is enough.
    """
    segs, circs = [], []
    cur, pts, kind, layer, closed = None, [], None, "0", False
    x0 = y0 = x1 = y1 = r = None

    def flush():
        nonlocal segs, circs
        if kind == "LINE" and None not in (x0, y0, x1, y1):
            segs.append(((x0, y0), (x1, y1), layer))
        elif kind == "LWPOLYLINE" and len(pts) >= 2:
            seq = pts + [pts[0]] if closed else pts
            for a, b in zip(seq, seq[1:]):
                segs.append((a, b, layer))
        elif kind in ("CIRCLE", "ARC") and None not in (x0, y0, r):
            circs.append((x0, y0, r, kind, layer))

    for code, val in read_tags(path):
        if code == 0:
            flush()
            kind = val if val in ("LINE", "LWPOLYLINE", "ARC", "CIRCLE") else None
            pts, closed, layer = [], False, "0"
            x0 = y0 = x1 = y1 = r = None
            continue
        if kind is None:
            continue
        if code == 8:
            layer = val
            continue
        try:
            f = float(val)
        except ValueError:
            continue
        if kind == "LWPOLYLINE":
            if code == 10:
                pts.append((f, None))
            elif code == 20 and pts and pts[-1][1] is None:
                pts[-1] = (pts[-1][0], f)
            elif code == 70:
                closed = bool(int(f) & 1)
        else:
            if code == 10:
                x0 = f
            elif code == 20:
                y0 = f
            elif code == 11:
                x1 = f
            elif code == 21:
                y1 = f
            elif code == 40:
                r = f
    flush()
    segs = [s for s in segs if None not in s[0] and None not in s[1]]
    return segs, circs


def bbox(points):
    xs = [p[0] for p in points]
    ys = [p[1] for p in points]
    return min(xs), min(ys), max(xs), max(ys)


def cluster_views(segs, gap):
    """Grid-bucket single-linkage on segment midpoints.

    The naive all-pairs version in dxf_circles.py is fine for 30 holes and
    hopeless for 15000 lines, so points are bucketed into gap-sized cells and
    only neighbouring cells are joined.
    """
    cell = gap
    parent = list(range(len(segs)))

    def find(a):
        while parent[a] != a:
            parent[a] = parent[parent[a]]
            a = parent[a]
        return a

    def union(a, b):
        ra, rb = find(a), find(b)
        if ra != rb:
            parent[ra] = rb

    buckets = defaultdict(list)
    for i, (a, b, _) in enumerate(segs):
        for p in (a, b):
            buckets[(int(p[0] // cell), int(p[1] // cell))].append(i)
    for (cx, cy), ids in buckets.items():
        for i in ids[1:]:
            union(ids[0], i)
        for dx in (0, 1):
            for dy in (-1, 0, 1):
                if dx == 0 and dy <= 0:
                    continue
                nb = buckets.get((cx + dx, cy + dy))
                if nb:
                    union(ids[0], nb[0])

    groups = defaultdict(list)
    for i in range(len(segs)):
        groups[find(i)].append(i)
    return list(groups.values())


def rectangles(segs, min_side=2.0):
    """Axis-aligned rectangles formed by four segments.

    Indexes horizontal and vertical segments by the coordinate they are
    constant in, then looks for two horizontals and two verticals whose ends
    meet. Openings in a drawing are drawn exactly this way.
    """
    hor, ver = defaultdict(list), defaultdict(list)
    for (a, b, _) in segs:
        if abs(a[1] - b[1]) < TOL and abs(a[0] - b[0]) >= min_side:
            hor[round(a[1], 2)].append((min(a[0], b[0]), max(a[0], b[0])))
        elif abs(a[0] - b[0]) < TOL and abs(a[1] - b[1]) >= min_side:
            ver[round(a[0], 2)].append((min(a[1], b[1]), max(a[1], b[1])))

    rects = []
    ys = sorted(hor)
    for i, y0 in enumerate(ys):
        for y1 in ys[i + 1:]:
            if y1 - y0 < min_side:
                continue
            if y1 - y0 > 400:
                break
            for (xa0, xa1) in hor[y0]:
                for (xb0, xb1) in hor[y1]:
                    if abs(xa0 - xb0) > TOL or abs(xa1 - xb1) > TOL:
                        continue
                    ok = 0
                    for x in (xa0, xa1):
                        for (va, vb) in ver.get(round(x, 2), []):
                            if va <= y0 + TOL and vb >= y1 - TOL:
                                ok += 1
                                break
                    if ok == 2:
                        rects.append((xa0, y0, xa1, y1))
    # de-duplicate
    seen, out = set(), []
    for r in rects:
        k = tuple(round(v, 2) for v in r)
        if k not in seen:
            seen.add(k)
            out.append(r)
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("path")
    ap.add_argument("--gap", type=float, default=12.0)
    ap.add_argument("--view", type=int)
    ap.add_argument("--origin", help="X,Y of the view's datum, in DXF units")
    ap.add_argument("--scale", type=float, default=1.0)
    ap.add_argument("--min-side", type=float, default=2.0)
    ap.add_argument("--max-rects", type=int, default=60)
    a = ap.parse_args()

    segs, circs = entities(a.path)
    groups = cluster_views(segs, a.gap)
    groups.sort(key=lambda g: -len(g))

    if a.view is None:
        print(f"{a.path}: {len(segs)} segments, {len(circs)} round, "
              f"{len(groups)} clusters at gap {a.gap}\n")
        for i, g in enumerate(groups[:25], 1):
            pts = [p for j in g for p in segs[j][:2]]
            x0, y0, x1, y1 = bbox(pts)
            print(f"  view {i:2d}: {len(g):6d} segs  "
                  f"{x1-x0:9.3f} x {y1-y0:9.3f}   "
                  f"at ({x0:10.3f}, {y0:10.3f})")
        return

    g = groups[a.view - 1]
    vsegs = [segs[j] for j in g]
    pts = [p for s in vsegs for p in s[:2]]
    x0, y0, x1, y1 = bbox(pts)
    print(f"view {a.view}: {len(vsegs)} segs, extent "
          f"{x1-x0:.3f} x {y1-y0:.3f} at ({x0:.3f}, {y0:.3f})")

    ox, oy = (float(v) for v in a.origin.split(",")) if a.origin else (x0, y0)
    s = a.scale
    rects = rectangles(vsegs, a.min_side)
    rects.sort(key=lambda r: -((r[2] - r[0]) * (r[3] - r[1])))
    print(f"{len(rects)} axis-aligned rectangles, biggest first "
          f"(origin {ox:.3f},{oy:.3f} scale {s}):\n")
    print(f"  {'w':>9} {'h':>9}   {'x0':>9} {'y0':>9} {'x1':>9} {'y1':>9}")
    for (rx0, ry0, rx1, ry1) in rects[:a.max_rects]:
        print(f"  {(rx1-rx0)*s:9.3f} {(ry1-ry0)*s:9.3f}   "
              f"{(rx0-ox)*s:9.3f} {(ry0-oy)*s:9.3f} "
              f"{(rx1-ox)*s:9.3f} {(ry1-oy)*s:9.3f}")


if __name__ == "__main__":
    main()
