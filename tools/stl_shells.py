#!/usr/bin/env python3
"""Split an STL into connected shells and report each one.

OpenSCAD's render summary prints a "Volumes" count but not where they are.
A count above 2 (outer space + the part) means either a detached lump of
plastic or a sealed internal cavity, and both are usually mistakes - a sealed
cavity is a hole a heat-set insert cannot reach, or a pocket that traps
support material.

A shell with NEGATIVE signed volume is an interior void. Positive is solid.

    python3 -I tools/stl_shells.py build/body_left.stl
"""
import struct
import sys
from collections import defaultdict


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
                        yield tuple(vs)
                        vs = []
            return
        n = struct.unpack("<I", fh.read(4))[0]
        for _ in range(n):
            d = struct.unpack("<12fH", fh.read(50))
            yield (d[3:6], d[6:9], d[9:12])


def key(v):
    return tuple(round(c, 4) for c in v)


def shells(faces):
    """Union-find over triangles sharing a vertex."""
    parent = list(range(len(faces)))

    def find(a):
        while parent[a] != a:
            parent[a] = parent[parent[a]]
            a = parent[a]
        return a

    def union(a, b):
        ra, rb = find(a), find(b)
        if ra != rb:
            parent[ra] = rb

    seen = {}
    for i, f in enumerate(faces):
        for v in f:
            k = key(v)
            if k in seen:
                union(i, seen[k])
            else:
                seen[k] = i

    groups = defaultdict(list)
    for i in range(len(faces)):
        groups[find(i)].append(i)
    return list(groups.values())


def signed_volume(faces, idx):
    tot = 0.0
    for i in idx:
        a, b, c = faces[i]
        tot += (a[0] * (b[1] * c[2] - b[2] * c[1])
                - a[1] * (b[0] * c[2] - b[2] * c[0])
                + a[2] * (b[0] * c[1] - b[1] * c[0])) / 6.0
    return tot


def main(paths):
    for path in paths:
        faces = list(tris(path))
        comps = shells(faces)
        comps.sort(key=lambda idx: -abs(signed_volume(faces, idx)))
        print(f"{path}: {len(faces)} facets, {len(comps)} shell(s)")
        for idx in comps:
            vol = signed_volume(faces, idx)
            lo = [min(v[i] for j in idx for v in faces[j]) for i in range(3)]
            hi = [max(v[i] for j in idx for v in faces[j]) for i in range(3)]
            kind = "solid" if vol > 0 else "VOID "
            print(f"  {kind} {vol/1000:9.3f} cm3  "
                  f"x {lo[0]:8.2f}..{hi[0]:8.2f}  "
                  f"y {lo[1]:7.2f}..{hi[1]:7.2f}  "
                  f"z {lo[2]:7.2f}..{hi[2]:7.2f}")


if __name__ == "__main__":
    main(sys.argv[1:])
