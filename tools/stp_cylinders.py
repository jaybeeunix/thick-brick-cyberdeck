#!/usr/bin/env python3
"""Extract cylinders and circles from a STEP file, with their axes.

The DXF tools answered where things are in a 2D view. A STEP model answers
what a drawing cannot: the perpendicular distance from a hinge's knuckle axis
to its bolt row, in three dimensions, without anyone holding a caliper.

Everything needed is in three entity types:

    CYLINDRICAL_SURFACE('', <placement>, <radius>)
    CIRCLE('', <placement>, <radius>)
    AXIS2_PLACEMENT_3D('', <origin point>, <axis dir>, <ref dir>)

so this resolves those references and prints radius, axis location and axis
direction for each. Bolt holes come out as a cluster of small equal radii in
a line; a knuckle comes out as a big one. No STEP library needed - the format
is a flat list of `#id = TYPE(args);` records.

    python3 -I tools/stp_cylinders.py FILE.stp
    python3 -I tools/stp_cylinders.py FILE.stp --rmin 1.0 --rmax 2.0
"""
import argparse
import re
from collections import defaultdict

REC = re.compile(r"#(\d+)\s*=\s*([A-Z_0-9]+)\s*\((.*)\)\s*$", re.S)
NUM = re.compile(r"[-+]?(?:\d+\.\d*|\.\d+|\d+)(?:[EeDd][-+]?\d+)?")


def load(path):
    """id -> (type, raw-arg-string). Records end at ';', not at newlines."""
    text = open(path, encoding="utf-8", errors="replace").read()
    text = text.split("DATA;", 1)[-1].split("ENDSEC", 1)[0]
    ents = {}
    for rec in text.split(";"):
        rec = rec.strip()
        if not rec.startswith("#"):
            continue
        m = REC.match(rec)
        if m:
            ents[int(m.group(1))] = (m.group(2), m.group(3))
    return ents


def refs(arg):
    return [int(n) for n in re.findall(r"#(\d+)", arg)]


def triple(ents, eid):
    """CARTESIAN_POINT or DIRECTION -> (x, y, z)."""
    if eid not in ents:
        return None
    _, arg = ents[eid]
    nums = NUM.findall(arg.split("(", 1)[-1])
    vals = [float(n.replace("D", "E").replace("d", "e")) for n in nums]
    return tuple(vals[:3]) if len(vals) >= 3 else None


def placement(ents, eid):
    """AXIS2_PLACEMENT_3D -> (origin, axis direction)."""
    if eid not in ents or ents[eid][0] != "AXIS2_PLACEMENT_3D":
        return None, None
    r = refs(ents[eid][1])
    origin = triple(ents, r[0]) if len(r) > 0 else None
    axis = triple(ents, r[1]) if len(r) > 1 else None
    return origin, axis


def last_number(arg):
    nums = NUM.findall(arg)
    return float(nums[-1].replace("D", "E").replace("d", "e")) if nums else None


def features(ents, kinds=("CYLINDRICAL_SURFACE", "CIRCLE")):
    out = []
    for eid, (kind, arg) in ents.items():
        if kind not in kinds:
            continue
        r = refs(arg)
        if not r:
            continue
        origin, axis = placement(ents, r[0])
        radius = last_number(arg.rsplit(",", 1)[-1])
        if origin and axis and radius:
            out.append({"id": eid, "kind": kind, "r": radius,
                        "o": origin, "a": axis})
    return out


def solids(ents):
    """Group geometry by MANIFOLD_SOLID_BREP.

    An assembly STEP places components with transforms, so coordinates from
    different parts are not comparable. Walking out from each solid keeps
    each one in its own frame, which is what stops you measuring between two
    parts that were never in the same space.
    """
    def walk(root):
        seen, stack = set(), [root]
        while stack:
            e = stack.pop()
            if e in seen or e not in ents:
                continue
            seen.add(e)
            stack.extend(refs(ents[e][1]))
        return seen

    out = []
    for eid, (kind, _) in ents.items():
        if kind != "MANIFOLD_SOLID_BREP":
            continue
        reach = walk(eid)
        pts = []
        for e in reach:
            if ents[e][0] == "VERTEX_POINT":
                r = refs(ents[e][1])
                p = triple(ents, r[0]) if r else None
                if p:
                    pts.append(p)
        if not pts:
            pts = [triple(ents, e) for e in reach
                   if ents[e][0] == "CARTESIAN_POINT"]
            pts = [p for p in pts if p]
        cyl = []
        for e in reach:
            k, arg = ents[e]
            if k != "CYLINDRICAL_SURFACE":
                continue
            r = refs(arg)
            o, a = placement(ents, r[0])
            rad = last_number(arg.rsplit(",", 1)[-1])
            if o and a and rad:
                cyl.append({"r": rad, "o": o, "a": a})
        out.append({"id": eid, "n": len(reach), "pts": pts, "cyl": cyl})
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("path")
    ap.add_argument("--rmin", type=float, default=0.0)
    ap.add_argument("--rmax", type=float, default=1e9)
    ap.add_argument("--kind", default="CYLINDRICAL_SURFACE,CIRCLE")
    ap.add_argument("--list", action="store_true", help="print every feature")
    ap.add_argument("--limit", type=int, default=40)
    ap.add_argument("--solids", action="store_true",
                    help="group by MANIFOLD_SOLID_BREP")
    a = ap.parse_args()

    ents = load(a.path)

    if a.solids:
        ss = solids(ents)
        print(f"{a.path}: {len(ents)} entities, {len(ss)} solid(s)\n")
        for sol in sorted(ss, key=lambda s: -s["n"]):
            pts = sol["pts"]
            bb = [(min(p[i] for p in pts), max(p[i] for p in pts))
                  for i in range(3)] if pts else None
            print(f"  solid #{sol['id']}: {sol['n']} ents, "
                  f"{len(sol['cyl'])} cylinders")
            if bb:
                print("     bbox " + "  ".join(
                    f"{ax} {bb[i][0]:9.2f}..{bb[i][1]:9.2f}"
                    for i, ax in enumerate("xyz")))
            sel = sorted({(round(c["r"], 3),
                           tuple(round(v, 2) for v in c["o"]),
                           tuple(round(v, 2) for v in c["a"]))
                          for c in sol["cyl"]
                          if a.rmin <= c["r"] <= a.rmax},
                         key=lambda t: -t[0])
            for rad, o, ax in sel[:a.limit]:
                print(f"       r{rad:7.3f}  o={o}  a={ax}")
        return

    feats = [f for f in features(ents, tuple(a.kind.split(",")))
             if a.rmin <= f["r"] <= a.rmax]
    print(f"{a.path}: {len(ents)} entities, {len(feats)} round features "
          f"in r {a.rmin}..{a.rmax}\n")

    byr = defaultdict(list)
    for f in feats:
        byr[round(f["r"], 3)].append(f)
    print(f"  {'radius':>8} {'dia':>8} {'count':>6}   axis directions")
    for r in sorted(byr):
        g = byr[r]
        dirs = sorted({tuple(round(c, 2) + 0.0 for c in f["a"]) for f in g})
        print(f"  {r:8.3f} {r*2:8.3f} {len(g):6d}   {dirs[:3]}")

    if a.list:
        print()
        for f in sorted(feats, key=lambda f: (-f["r"], f["o"])):
            print(f"  r{f['r']:7.3f} {f['kind'][:4]} "
                  f"o=({f['o'][0]:9.3f},{f['o'][1]:9.3f},{f['o'][2]:9.3f}) "
                  f"a=({f['a'][0]:5.2f},{f['a'][1]:5.2f},{f['a'][2]:5.2f})")


if __name__ == "__main__":
    main()
