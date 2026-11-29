#!/usr/bin/env python3
"""Bounding box and volume of an STL. Cheap sanity check on an export.

OpenSCAD writes ASCII by default and binary with --export-format, so handle
both rather than depending on how the export happened to be invoked.
"""
import struct, sys


def tris(path):
    with open(path, "rb") as fh:
        head = fh.read(80)
        if head.lstrip()[:5] == b"solid":
            fh.seek(0)
            vs = []
            for ln in fh:
                w = ln.split()
                if w and w[0] == b"vertex":
                    vs.append(tuple(float(x) for x in w[1:4]))
                    if len(vs) == 3:
                        yield vs[0], vs[1], vs[2]
                        vs = []
            return
        n = struct.unpack("<I", fh.read(4))[0]
        for _ in range(n):
            d = struct.unpack("<12fH", fh.read(50))
            yield d[3:6], d[6:9], d[9:12]

for path in sys.argv[1:]:
    lo = [1e9]*3
    hi = [-1e9]*3
    vol = 0.0
    for a, b, c in tris(path):
        for v in (a, b, c):
            for i in range(3):
                lo[i] = min(lo[i], v[i]); hi[i] = max(hi[i], v[i])
        # signed tetrahedron volume about the origin
        vol += (a[0]*(b[1]*c[2]-b[2]*c[1])
              - a[1]*(b[0]*c[2]-b[2]*c[0])
              + a[2]*(b[0]*c[1]-b[1]*c[0])) / 6.0
    size = [hi[i]-lo[i] for i in range(3)]
    print(f"{path:28s} {size[0]:8.2f} x {size[1]:7.2f} x {size[2]:6.2f} mm"
          f"   {abs(vol)/1000:8.1f} cm3")
