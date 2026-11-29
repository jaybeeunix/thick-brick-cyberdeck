// ===========================================================================
// Interference check: keyboard tray & screen housing against body and each other
//
// Both tray and screen are modelled in the CLOSED pose in body coordinates, so
// putting either anywhere in its travel is one rotation about its hinge.
// Intersecting the solids and measuring the result is the only way to know the
// fold actually works.
//
//     for a in 0 20 45 70 95; do
//       openscad -D "tray_a=$a" -o /tmp/c.stl src/check_clash.scad
//       python3 -I tools/stl_bbox.py /tmp/c.stl
//     done
//     for a in 0 10 25 45 90 110 120 125; do
//       openscad -D 'mode="scr"' -D "scr_a=$a" -o /tmp/c.stl src/check_clash.scad
//       python3 -I tools/stl_bbox.py /tmp/c.stl
//     done
//
// An EMPTY result is a pass (closed tray a=0 returns a zero-thickness contact
// patch on the ledge top, 0.0 cm3). Any result with real volume is a clash.
// ===========================================================================

include <params.scad>
use <body.scad>
use <kbd_tray.scad>
use <screen.scad>

mode   = "kbd";  // "kbd" | "scr" | "scr_kbd"
tray_a = 0;      // tray opening angle, degrees. kbd_open_deg is fully open.
scr_a  = 0;      // screen service angle, degrees.

module scr_rot() {
    translate([0, scr_hinge_y, scr_hinge_z]) rotate([scr_a, 0, 0])
        translate([0, -scr_hinge_y, -scr_hinge_z]) screen_whole();
}

module tray_rot() {
    translate([0, kbd_hinge_y, kbd_hinge_z]) rotate([-tray_a, 0, 0])
        translate([0, -kbd_hinge_y, -kbd_hinge_z]) kbd_tray();
}

if (mode == "kbd") {
    intersection() { body_whole(); tray_rot(); }
} else if (mode == "scr") {
    intersection() {
        union() { body_whole(); cover("left"); cover("right"); }
        scr_rot();
    }
} else if (mode == "scr_kbd") {
    intersection() { scr_rot(); tray_rot(); }
}
