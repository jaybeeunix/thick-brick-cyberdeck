// ===========================================================================
// Keyboard tray
//
// Carries the Keychron K3 V2 and hinges off the bottom of the body. Modelled
// in the CLOSED pose, in case coordinates, so it shares a frame with
// body.scad and the assembly view can show the real part instead of a proxy.
//
//   X  across the case, centred
//   Y  0 at the body's rear face. The tray lives at y 58.19 .. 82.09, so its
//      y1 face is the outside of the folded package - and the UNDERSIDE once
//      the tray folds down.
//   Z  0 at the desk. The tray hangs from z 13.95 (the hinge) to 166.15.
//
// Which way round the keyboard sits is an ergonomic choice with a clear
// answer. The hinge end becomes the REAR when the tray folds down, so putting
// the keyboard at the hinge end leaves the spare 24 mm at the far end, under
// the user's hands - a palm rest. The other way round would put a blank strip
// between the screen and the keyboard and push the keyboard further from a
// touchscreen you have to reach over it.
//
// Thickness, from the outside in:
//
//      82.09  outer face / underside when open
//      79.69  floor inner face - the keyboard sits on this
//      67.69  top of the keyboard's own case; the palm rest is level with it
//      58.19  rim, level with the tallest keycap
//
// Covered here: shell (flush with body base, square open-pose rear corners,
// base front-edge fillet extended up through the closed front corners),
// keyboard pocket, palm rest, 10 stepped mount posts, hinge leaf recesses and
// bosses, knuckle relief, open-top cable trough and internal base drop,
// centreline split and two spine bars.
// ===========================================================================

include <params.scad>

part      = "whole";

corner_r  = case_corner_r;
inner_r   = max(corner_r - wall_t, 1.5);
eps       = 0.01;
$fn       = 32;

// A slab standing in the XZ plane, extruded through Y, corners rounded.
module slab(w, z0, z1, y0, y1, r) {
    hull() for (x = [-w/2 + r, w/2 - r], z = [z0 + r, z1 - r])
        translate([x, y0, z]) rotate([-90, 0, 0]) cylinder(h = y1 - y0, r = r);
}

tray_z0 = kbd_hinge_z;
tray_z1 = kbd_hinge_z + kbd_tray_h;

// ---------------------------------------------------------------------------

// Flush with the body base: square corners at z = tray_z0 (open-pose back
// corners flush with ledge), top XZ corners rounded by corner_r, and the
// base ledge's Z-axis corner_r front fillets extended full-height along the
// closed front (= open underside) left/right edges.
module tray_outer() {
    intersection() {
        hull() {
            translate([-kbd_tray_w/2, y_kbd0, tray_z0])
                cube([kbd_tray_w, 1, kbd_tray_h]);
            for (x = [-kbd_tray_w/2 + corner_r, kbd_tray_w/2 - corner_r])
                translate([x, y_kbd1 - corner_r, tray_z0])
                    cylinder(h = kbd_tray_h, r = corner_r);
        }
        hull() {
            translate([-kbd_tray_w/2, y_kbd0, tray_z0])
                cube([kbd_tray_w, kbd_tray_t, 1]);
            for (x = [-kbd_tray_w/2 + corner_r, kbd_tray_w/2 - corner_r])
                translate([x, y_kbd0, tray_z1 - corner_r])
                    rotate([-90, 0, 0])
                        cylinder(h = kbd_tray_t, r = corner_r);
        }
    }
}

// Mounting screws: up from under the tray into the keyboard's own pilots,
// which the removed bottom case used to provide. Clearance plus a head
// counterbore, not bosses - see the note in params.
//
// Keyboard coordinates are offsets from its REAR-LEFT corner; the keyboard
// is centred in x and its rear sits at the pocket's low-z end, which is the
// hinge end (plus kbd_mount_rear_off toward the user / +z, away from pivot).
// Viewer's LEFT is case +x (side_x("left") = +1), so p[0] running
// left-to-right maps along -x (same handedness rule as mb_cx(x) = -x).
function mount_x(p) = kbd_size[0]/2 - p[0];
function mount_z(p) = kbd_z0 + kbd_mount_rear_off + p[1];

// Posts stand up off the floor to meet the keyboard's underside, replacing
// the bosses the removed bottom case used to provide. The screws come down
// through the keyboard - its plate is already countersunk - and thread into
// these.
// Each post is its own height - p[2] - because the keyboard's underside is
// stepped, not a single tilted plane. 10.4 at the rear pair down to 7.6 at
// the front.
module mount_posts() {
    for (p = kbd_mount_xz)
        translate([mount_x(p), tray_floor_in, mount_z(p)]) rotate([90, 0, 0])
            cylinder(h = p[2], d = kbd_post_od, $fn = 32);
}

module mount_pilots() {
    for (p = kbd_mount_xz)
        translate([mount_x(p), tray_floor_in - p[2] - eps, mount_z(p)])
            rotate([-90, 0, 0])
                cylinder(h = kbd_post_bore_z + eps, d = kbd_post_pilot,
                         $fn = 24);
}

// Pocket the keyboard drops into, keys facing out toward the panel.
//
// RETENTION IS NOW SOLVED by those screws - the note below is kept for the
// record of what the alternative would have been.
//
// WAS: RETENTION IS NOT SOLVED. The pocket locates the keyboard on four sides and
// the floor carries it, so the only way out is the keycap direction - blocked
// by the panel when shut and by gravity when open. That is probably enough to
// stop it falling out and certainly not enough to stop it rattling. The K3
// has no external mounting points to screw into, so the likely answer is a
// foam or TPU gasket round the pocket wall, co-printed on the toolchanger.
// Left out rather than guessed at.
module kbd_pocket() {
    w = kbd_size[0] + 2*kbd_clr_xy;
    hull() {
        translate([-w/2, y_kbd0 - eps, kbd_z0])
            cube([w, 1, kbd_z1 - kbd_z0]);
        for (x = [-w/2 + inner_r, w/2 - inner_r])
            translate([x, tray_floor_in - inner_r, kbd_z0])
                cylinder(h = kbd_z1 - kbd_z0, r = inner_r);
    }
}

// Palm rest: the spare length beyond the keyboard, cut down to the height of
// the keyboard's own case rather than left as a trough at the rim. Resting
// your palms in a 9.5 mm well would be worse than no palm rest at all. Both
// side walls taper down smoothly over tray_wall_chamfer into the palm rest,
// and the top-front wrist edge is rounded by tray_palm_r.
module palm_cut() {
    z_ch0 = tray_palm_z[0] - tray_wall_chamfer;
    translate([-kbd_tray_w/2 - eps, y_kbd0 - eps, tray_palm_z[0]])
        cube([kbd_tray_w + 2*eps, kbd_case_top_y - y_kbd0 + eps,
              tray_z1 - tray_palm_z[0] + eps]);
    translate([-kbd_tray_w/2 - eps, 0, 0]) rotate([90, 0, 90])
        linear_extrude(kbd_tray_w + 2*eps)
            polygon([
                [y_kbd0 - eps,         z_ch0],
                [kbd_case_top_y + eps, tray_palm_z[0] + eps],
                [y_kbd0 - eps,         tray_palm_z[0] + eps]
            ]);
    if (tray_palm_r > 0)
        translate([-kbd_tray_w/2 - eps, 0, 0]) rotate([90, 0, 90])
            linear_extrude(kbd_tray_w + 2*eps)
                difference() {
                    translate([kbd_case_top_y - eps, tray_z1 - tray_palm_r])
                        square([tray_palm_r + eps, tray_palm_r + eps]);
                    translate([kbd_case_top_y + tray_palm_r, tray_z1 - tray_palm_r])
                        circle(r = tray_palm_r, $fn = 48);
                }
}

// ---------------------------------------------------------------------------
// Hinge
//
// The moving leaf lies in a 3.575 mm recess (2.075 half-gap + 1.5 leaf) in the
// tray's BOTTOM face, running the full depth of it - the leaf is 24 from the
// axis and the tray is 23.1 deep, which is as close to designed-for as this gets.
//
// Bottom face rather than the front face because of where the screws have to
// go: from the bottom they run UP into the solid end of the tray, where a
// local boss costs nothing. From the front face they would have to pass
// through a 2.4 mm floor and into the space the keyboard occupies.
// ---------------------------------------------------------------------------
function leaf_x(sx) = sx * kbd_leaf_move_cx;

module leaf_recess(sx) {
    w = kbd_hinge_leaf[1] + 2*clr_slip;
    translate([leaf_x(sx) - w/2, y_kbd0 - eps, tray_z0 - eps])
        cube([w, kbd_tray_t + 2*eps, kbd_leaf_seat_off + eps]);
}

module leaf_bores(sx) {
    for (y = kbd_bore_y)
        translate([leaf_x(sx), y, tray_z0 + kbd_leaf_seat_off - eps])
            cylinder(h = kbd_hinge_insert_len + eps, d = kbd_hinge_insert_od,
                     $fn = 24);
}

// The knuckle is centred on the tray's front-bottom edge, so half of it wants
// to be inside the tray. The ledge already gives up the other half.
module knuckle_relief() {
    w = kbd_hinge_span_axis + 2*clr_slip;
    for (sx = [-1, 1])
        translate([sx*kbd_hinge_cx - w/2, kbd_hinge_y, kbd_hinge_z])
            rotate([0, 90, 0]) cylinder(h = w, r = kbd_swing_r, $fn = 48);
}

// Cable trough behind the keyboard: open-top USB-C plug bay (x = -16..+36,
// full depth z = 15.95..28.95, open to rim -y for zero overhang and drop-in
// plug access) feeding the lateral run on the LEFT (+x) half to the internal
// base drop (above tray_spine_lo, also open to the rim; outer wall sealed).
module cable_trough() {
    // 1. Open-top USB-C plug bay (x = -16..+36, full plug depth to rear wall):
    translate([kbd_plug_pocket_x[0], y_kbd0 - eps, kbd_trough_z[0]])
        cube([kbd_plug_pocket_x[1] - kbd_plug_pocket_x[0],
              tray_floor_in - y_kbd0 + eps,
              kbd_z0 - kbd_trough_z[0] + eps]);

    // 2. Lateral cable channel on LEFT (+x) half ONLY (x = +36..+130.5):
    //    Runs wholly above tray_spine_lo, open to the rim (-y), zero overhang.
    translate([kbd_plug_pocket_x[1] - eps, y_kbd0 - eps, kbd_trough_open_z0])
        cube([kbd_trough_x_hi - kbd_plug_pocket_x[1] + eps,
              tray_floor_in - y_kbd0 + eps,
              kbd_z0 - kbd_trough_open_z0 + eps]);
}

// Internal crossing down through z = tray_z0 directly into body.scad's
// open-top base trench; the tray's outer front wall stays completely sealed.
module cable_pass() {
    translate([kbd_pass_x[0], y_kbd0 - eps, tray_z0 - eps])
        cube([kbd_pass_x[1] - kbd_pass_x[0],
              tray_floor_in - y_kbd0 + eps,
              kbd_trough_open_z0 - tray_z0 + 2*eps]);
}

// ---------------------------------------------------------------------------
// Split. Same centreline rule as the body, tied by bars in the two regions
// that are solid right through: the thickened hinge end and the palm rest.
// ---------------------------------------------------------------------------
module tray_spine(yr, zr) {
    translate([-tray_spine_span/2, yr[0], zr[0]])
        cube([tray_spine_span, tray_spine[0] + spine_clr,
              tray_spine[1] + spine_clr]);
}

module half_keep(side) {
    translate([(side == "left") ? 0 : -kbd_tray_w, y_kbd0 - eps, tray_z0 - eps])
        cube([kbd_tray_w, kbd_tray_t + 2*eps, kbd_tray_h + 2*eps]);
}

// ---------------------------------------------------------------------------

module kbd_tray() {
    difference() {
        union() {
            difference() {
                tray_outer();
                kbd_pocket();
                palm_cut();
            }
            if (kbd_mount_known) mount_posts();
        }
        knuckle_relief();
        cable_trough();
        cable_pass();
        if (kbd_mount_known) mount_pilots();
        for (sx = [-1, 1]) { leaf_recess(sx); leaf_bores(sx); }
        tray_spine(tray_spine_lo_y, tray_spine_lo_z);
        tray_spine(tray_spine_hi_y, tray_spine_hi_z);
    }
}

if      (part == "whole") kbd_tray();
else scale(apply_shrink ? [shrink_scale, 1, shrink_scale] : [1, 1, 1])
    intersection() { kbd_tray(); half_keep(part); }

echo(str("Keyboard tray [", part, "]: ", kbd_tray_w, " x ", kbd_tray_h,
         " x ", kbd_tray_t, " mm, half ", kbd_tray_w/2));
echo(str("  pocket z ", kbd_z0, "..", kbd_z1, ", palm rest ", tray_palm_z,
         " at y ", kbd_case_top_y, ", front fillet r=", tray_palm_r,
         " ok=", tray_palm_fillet_ok));
echo(str("  moving leaf x +/-", kbd_leaf_move_cx, ", recess ",
         kbd_leaf_seat_off, " deep, bores up from z ",
         tray_z0 + kbd_leaf_seat_off, " at y ", kbd_bore_y));
echo(str("  spine bars: low y ", tray_spine_lo_y, " z ", tray_spine_lo_z,
         "; high y ", tray_spine_hi_y, " z ", tray_spine_hi_z));
echo(str("  ", len(kbd_mount_xz), " mount posts, ", kbd_post_od,
         " OD, heights ", [for (p = kbd_mount_xz) p[2]]));
echo(str("    pilot ", kbd_post_pilot, " x ", kbd_post_bore_z,
         " deep; screw needs ", kbd_post_grip, " past the keyboard -> ok=",
         kbd_post_ok));
echo(str("  port x ", kbd_port_x, ", y ", kbd_port_y_bot - kbd_port_h, "..",
         kbd_port_y_bot, "; trough y ", y_kbd0, "..", tray_floor_in,
         " z ", kbd_trough_z, "; internal drop at x ", kbd_pass_x));
