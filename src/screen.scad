// ===========================================================================
// Screen housing - v2 (vertical)
//
// Carries the Zhaocailin 12.3" 1920x720 touchscreen on the front of the body,
// hung from its top edge on Framework's 4.0 kg display hinges. Modelled in
// the CLOSED pose in case coordinates so it shares a frame with body.scad
// and can be checked directly in check_clash.scad.
//
//   X  across the case, centred. left = +x, right = -x (as it faces you).
//   Y  0 at the body's rear face. Screen occupies y = 29.80 .. 57.19.
//   Z  0 at the desk. Screen occupies z = 28.95 .. 165.75.
//
// Two-half slide-together clamshell split at x = 0 (156.4 x 136.8 mm halves,
// printable within the 270 x 270 mm bed). Captured in XZ around the 308 x 132
// panel slab, bolted from the rear through the panel's 4x M4 bosses so the
// 1.35 mm front bezel lip never loads the flush glass, tied across x = 0 by
// 2x Ø3.0 steel dowels in the bottom alignment boss plus a hidden Y-step lap
// in the top bezel beam.
//
// Covered here: stepped rear clearance shell (125 deg service swing), open
// bump-top pocket (OSD controls, speaker grilles, 3.5 mm headphone jack),
// STEP-traced screen-side hinge bosses (Zone A/B lands + M3 insert bores +
// barrel/shaft reliefs), 4x M4 CSK mounts, Option A left-side display USB-C
// cable slot, bottom dowel seam boss, and centreline split with top lap.
// ===========================================================================

include <params.scad>

part      = "whole";

corner_r  = 6.0;
boss_sink = 0.6;
eps       = 0.01;
$fn       = 32;

// ---------------------------------------------------------------------------
// Primitives
// ---------------------------------------------------------------------------

// A slab standing in the XZ plane, extruded through Y, four XZ corners rounded.
module slab(w, z0, z1, y0, y1, r) {
    hull() for (x = [-w/2 + r, w/2 - r], z = [z0 + r, z1 - r])
        translate([x, y0, z]) rotate([-90, 0, 0]) cylinder(h = y1 - y0, r = r);
}

// Like slab(), with rounded bottom corners and a square top edge at z1.
module rear_stepped_slab(w, z0, z1, y0, y1, r) {
    hull() {
        for (x = [-w/2 + r, w/2 - r])
            translate([x, y0, z0 + r]) rotate([-90, 0, 0]) cylinder(h = y1 - y0, r = r);
        translate([-w/2, y0, z1 - eps]) cube([w, y1 - y0, eps]);
    }
}

// Symmetric +/-X helper matching body.scad.
module sx_box(xr, y0, y1, z0, z1, sx) {
    translate([sx > 0 ? xr[0] : -xr[1], y0, z0])
        cube([xr[1] - xr[0], y1 - y0, z1 - z0]);
}

// Arch standing in XZ (flat bottom at z0, rounded top corners radius r at z1).
module xz_arch(x0, x1, z0, z1, y0, y1, r) {
    hull() {
        translate([x0, y0, z0]) cube([x1 - x0, y1 - y0, eps]);
        for (x = [x0 + r, x1 - r])
            translate([x, y0, z1 - r]) rotate([-90, 0, 0])
                cylinder(h = y1 - y0, r = r);
    }
}

// ---------------------------------------------------------------------------
// Outer shell & main interior cavities
// ---------------------------------------------------------------------------

// Sloped shoulder risers (|x| = [scr_bump_open_x, scr_knuckle_x[0]]) tying both
// shoulder roofs (z = scr_rear_top_z) up into the top bezel (z = body_h) while
// clearing the body's top edge across the full 0..125 deg service swing.
module scr_shoulder_risers() {
    x0 = scr_bump_open_x - boss_sink;
    x1 = scr_knuckle_x[0];
    for (sx = [-1, 1])
        translate([sx > 0 ? x0 : -x1, 0, 0])
            rotate([90, 0, 90])
                linear_extrude(height = x1 - x0)
                    polygon([
                        [scr_shoulder_ramp_y0,     scr_rear_top_z - boss_sink],
                        [y_scr_panel0 + boss_sink, scr_rear_top_z - boss_sink],
                        [y_scr_panel0 + boss_sink, body_h],
                        [y_scr_panel0,             body_h],
                        [scr_shoulder_ramp_y0,     scr_rear_top_z]
                    ]);
}

module scr_outer() {
    union() {
        slab(scr_outer_w, scr_rise, body_h, y_scr_panel0, y_scr1, corner_r);
        rear_stepped_slab(scr_outer_w, scr_rise, scr_rear_top_z,
                          y_scr0, y_scr_panel0 + boss_sink, corner_r);
        scr_shoulder_risers();
    }
}

// Pocket holding the 308 x 132 x 12.15 panel slab (with axial slip in front
// of the glass so tightening the rear M4 screws never stresses the panel).
module scr_panel_pocket() {
    slab(scr_panel_w, scr_panel_z0 - scr_panel_clr, scr_panel_z1 + scr_panel_clr,
         y_scr_panel0 - eps, y_scr_lip0, scr_panel_r);
}

// Front bezel window leaving scr_lip [4, 4, 6, 4] around the panel perimeter.
module scr_bezel_cut() {
    slab(scr_aperture[0], scr_panel_z0 + scr_lip[2], scr_panel_z1 - scr_lip[0],
         y_scr_lip0 - eps, y_scr1 + eps, scr_aperture_r);
}

// Hollow void behind the panel slab (accommodates the centred 11.34 mm bump,
// hinge brackets outboard, and straight USB-C plug/cable on the left).
module scr_rear_cav() {
    slab(scr_panel_w, scr_panel_z0 - scr_panel_clr, scr_rear_top_z - wall_t,
         y_scr_rear_in, y_scr_panel0 + boss_sink + eps, scr_panel_r);
}

// Open pocket exposing the whole top face of the bump (OSD buttons, speaker
// grilles, 3.5 mm headphone jack) while preserving the front bezel frame.
module scr_bump_top_cut() {
    translate([-scr_bump_open_x, y_scr0 - eps, scr_bump_open_z])
        cube([2*scr_bump_open_x, y_scr_panel0 - y_scr0 + 2*eps,
              body_h + 2*eps - scr_bump_open_z]);
}

// Open roof above the hinge zones (|x| >= scr_knuckle_x[0]) while keeping the
// dust-closed shoulder roof across |x| = [scr_bump_open_x, scr_knuckle_x[0]].
module scr_hinge_top_open() {
    for (sx = [-1, 1])
        sx_box([scr_knuckle_x[0], scr_panel_w/2],
               y_scr_rear_in - eps, y_scr_panel0 + eps,
               scr_rear_top_z - wall_t - eps, scr_rear_top_z + eps, sx);
}

// ---------------------------------------------------------------------------
// Internal structure (rooted by boss_sink into adjacent walls)
// ---------------------------------------------------------------------------

// Cheeks framing the left and right edges of the open bump-top pocket.
module scr_bump_cheeks() {
    for (sx = [-1, 1])
        sx_box([scr_bump_open_x, scr_bump_open_x + scr_bump_cheek_w],
               y_scr0, y_scr_panel0,
               scr_bump_open_z - boss_sink, scr_rear_top_z, sx);
}

// Stepped hinge mounting pads supporting LCD_BRK Zone A (y = 35.80) and Zone B
// (y = 36.30), rooted into the rear wall and outer side wall.
module scr_hinge_bosses(sx) {
    sx_box(scr_boss_a_x,    y_scr0, scr_hinge_land_a_y,
           scr_boss_a_z[0],    scr_boss_a_z[1],    sx);
    sx_box(scr_boss_a_lo_x, y_scr0, scr_hinge_land_a_y,
           scr_boss_a_lo_z[0], scr_boss_a_lo_z[1], sx);
    sx_box(scr_boss_b_x,    y_scr0, scr_hinge_land_b_y,
           scr_boss_b_z[0],    scr_boss_b_z[1],    sx);
    sx_box(scr_boss_b_in_x, y_scr0, scr_hinge_land_b_y,
           scr_boss_b_in_z[0], scr_boss_b_in_z[1], sx);
}

// Bottom centreline alignment boss below the bump (z < 47.225).
module scr_seam_boss() {
    translate([-scr_seam_boss_hw, y_scr0, scr_seam_boss_z[0] - boss_sink])
        cube([2*scr_seam_boss_hw, scr_seam_boss_y1 - y_scr0,
              scr_seam_boss_z[1] - (scr_seam_boss_z[0] - boss_sink)]);
}

// Dust-tight interior housings enclosing both bottom-rear finger notches,
// rooted boss_sink into the rear wall and bottom floor and flush with y_scr_panel0.
// Clipped at z0 so the offset r + wall_t corner cylinder never protrudes below scr_rise.
module scr_notch_housings() {
    x0 = scr_notch_x[0] - wall_t;
    x1 = scr_notch_x[1] + wall_t;
    z0 = scr_panel_z0 - scr_panel_clr - boss_sink;
    z1 = scr_rise + scr_notch_h + wall_t;
    r  = scr_notch_r + wall_t;
    y0 = y_scr_rear_in - boss_sink;
    y1 = y_scr_panel0 - eps;
    for (sx = [-1, 1]) {
        ax0 = sx > 0 ? x0 : -x1;
        ax1 = sx > 0 ? x1 : -x0;
        intersection() {
            hull() {
                translate([ax0, y0, z0]) cube([ax1 - ax0, y1 - y0, (z1 - r) - z0]);
                for (x = [ax0 + r, ax1 - r])
                    translate([x, y0, z1 - r]) rotate([-90, 0, 0])
                        cylinder(h = y1 - y0, r = r);
            }
            translate([ax0 - eps, y0 - eps, z0])
                cube([ax1 - ax0 + 2*eps, y1 - y0 + 2*eps, z1 - z0 + eps]);
        }
    }
}

// Dust-tight interior housings backing the rear BASE_BRK M2.5 screw-head pockets.
module scr_m25_pkt_housings() {
    for (sx = [-1, 1])
        sx_box([scr_m25_pkt_x[0] - wall_t, scr_panel_w/2 + boss_sink],
               min(y_scr_rear_in, scr_m25_pkt_y1) - boss_sink, scr_m25_pkt_y1 + wall_t,
               scr_m25_pkt_z[0] - wall_t, scr_m25_pkt_z[1] + wall_t, sx);
}

// ---------------------------------------------------------------------------
// Final bores & cutouts
// ---------------------------------------------------------------------------

// Relief for LCD_BRK barrel/bends and swept AXIS/BASE_BRK across 0..125 deg.
module scr_barrel_relief(sx) {
    sx_box(scr_brl_in_x,  y_scr0 - eps, scr_brl_in_y1,
           scr_brl_in_z0,  body_h + eps, sx);
    sx_box(scr_brl_lcd_x, y_scr0 - eps, scr_brl_lcd_y1,
           scr_brl_lcd_z0, body_h + eps, sx);
    sx_box(scr_brl_out_x, y_scr0 - eps, scr_brl_out_y1,
           scr_brl_out_z0, body_h + eps, sx);
}

// Three blind M3 heat-set insert bores per side, normal to each Zone A/B land.
module scr_hinge_bores(sx) {
    for (h = scr_hinge_holes)
        translate([sx*h[0], h[1] + eps, h[2]]) rotate([90, 0, 0])
            cylinder(h = scr_hinge_bore_d + eps, d = scr_hinge_insert_od,
                     $fn = 24);
}

// Four countersunk M4 through-holes in the rear wall (clamp panel bump).
module scr_m4_holes() {
    for (x = scr_m4_xs, z = scr_m4_zs) {
        translate([x, y_scr0 - eps, z]) rotate([-90, 0, 0]) {
            cylinder(h = wall_t + 2*eps, d = scr_m4_bore_d, $fn = 24);
            cylinder(h = scr_m4_csk_h + eps, d1 = scr_m4_csk_d,
                     d2 = scr_m4_bore_d, $fn = 24);
        }
    }
}

// Option A display USB-C cable crossing slot (LEFT +X side only).
module scr_cable_slot() {
    w  = disp_pass_scr_x[1] - disp_pass_scr_x[0];
    cx = (disp_pass_scr_x[0] + disp_pass_scr_x[1])/2;
    hull() for (z = [disp_pass_z[0] + w/2, disp_pass_z[1] - w/2])
        translate([cx, y_scr0 - eps, z]) rotate([-90, 0, 0])
            cylinder(h = wall_t + 2*eps, d = w, $fn = 32);
}

// Horizontal bores through the bottom seam boss for 2x Ø3.0 steel dowels.
module scr_dowel_bores() {
    for (z = scr_dowel_zs)
        translate([-scr_dowel_span/2, scr_dowel_y, z]) rotate([0, 90, 0])
            cylinder(h = scr_dowel_span, d = scr_dowel_d, $fn = 24);
}

// Bottom-rear finger pull recesses opening through z = scr_rise and y = y_scr0
// while leaving a solid wall_t pull face at y = scr_notch_y1..y_scr_panel0,
// with a convex scr_notch_lip_r fillet on the bottom-front pull edge.
module scr_finger_notches() {
    for (sx = [-1, 1]) {
        ax0 = sx > 0 ? scr_notch_x[0] : -scr_notch_x[1];
        ax1 = sx > 0 ? scr_notch_x[1] : -scr_notch_x[0];
        xz_arch(ax0, ax1,
                scr_rise - eps, scr_rise + scr_notch_h,
                y_scr0 - eps, scr_notch_y1, scr_notch_r);
        if (scr_notch_lip_r > 0)
            translate([ax0, 0, 0]) rotate([90, 0, 90])
                linear_extrude(ax1 - ax0)
                    difference() {
                        translate([scr_notch_y1 - eps, scr_rise - eps])
                            square([scr_notch_lip_r + eps, scr_notch_lip_r + eps]);
                        translate([scr_notch_y1 + scr_notch_lip_r,
                                   scr_rise + scr_notch_lip_r])
                            circle(r = scr_notch_lip_r, $fn = 32);
                    }
    }
}

// Symmetric rear clearance pockets for the 4x M2.5 BASE_BRK screw heads per side.
module scr_m25_screw_pockets() {
    r = scr_m25_pkt_r;
    for (sx = [-1, 1]) {
        ax0 = sx > 0 ? scr_m25_pkt_x[0] : -scr_m25_pkt_x[1];
        ax1 = sx > 0 ? scr_m25_pkt_x[1] : -scr_m25_pkt_x[0];
        hull() for (x = [ax0 + r, ax1 - r], z = [scr_m25_pkt_z[0] + r, scr_m25_pkt_z[1] - r])
            translate([x, y_scr0 - eps, z]) rotate([-90, 0, 0])
                cylinder(h = scr_m25_pkt_y1 - (y_scr0 - eps), r = r, $fn = 24);
    }
}

// ---------------------------------------------------------------------------
// Assembly & split parts
// ---------------------------------------------------------------------------

module screen_whole() {
    difference() {
        union() {
            difference() {
                scr_outer();
                scr_panel_pocket();
                scr_bezel_cut();
                scr_rear_cav();
                scr_bump_top_cut();
                scr_hinge_top_open();
            }
            scr_bump_cheeks();
            for (sx = [-1, 1]) scr_hinge_bosses(sx);
            scr_seam_boss();
            scr_notch_housings();
            scr_m25_pkt_housings();
        }
        for (sx = [-1, 1]) { scr_barrel_relief(sx); scr_hinge_bores(sx); }
        scr_m4_holes();
        scr_cable_slot();
        scr_dowel_bores();
        scr_finger_notches();
        scr_m25_screw_pockets();
    }
}

module half_keep(side) {
    translate([(side == "left") ? 0 : -scr_outer_w, y_scr0 - eps, scr_rise - eps])
        cube([scr_outer_w, scr_outer_t + 2*eps, scr_outer_h + 2*eps]);
}

module top_lap_tab() {
    translate([-scr_top_lap_x, y_scr_panel0, scr_panel_z1 + scr_panel_clr])
        cube([scr_top_lap_x + boss_sink, scr_top_lap_y1 - y_scr_panel0,
              body_h - (scr_panel_z1 + scr_panel_clr)]);
}

module top_lap_slot() {
    translate([-scr_top_lap_x - clr_slip, y_scr_panel0 - eps,
               scr_panel_z1 + scr_panel_clr - eps])
        cube([scr_top_lap_x + clr_slip + eps,
              scr_top_lap_y1 - y_scr_panel0 + clr_slip + eps,
              body_h - (scr_panel_z1 + scr_panel_clr) + 2*eps]);
}

module screen_half(side) {
    if (side == "left")
        union() {
            intersection() { screen_whole(); half_keep("left"); }
            top_lap_tab();
        }
    else
        difference() {
            intersection() { screen_whole(); half_keep("right"); }
            top_lap_slot();
        }
}

module print_xz() { scale(apply_shrink ? [shrink_scale, 1, shrink_scale] : [1, 1, 1]) children(); }

if      (part == "whole") screen_whole();
else if (part == "left" || part == "right") print_xz() screen_half(part);

echo(str("Screen v2 [", part, "]: ", scr_outer_w, " x ", scr_outer_h, " x ",
         scr_outer_t, " mm (rear step z=", scr_rear_top_z, ")"));
echo(str("  pocket ", scr_panel_w, " x ", scr_panel_h, " y=", y_scr_panel0,
         "..", y_scr_lip0, "; aperture ", scr_aperture, " lip=", scr_lip));
echo(str("  4x M4 CSK x=", scr_m4_xs, " z=", scr_m4_zs, "; engage_ok=",
         scr_m4_engage_ok));
echo(str("  hinge lands y=", scr_hinge_land_a_y, "/", scr_hinge_land_b_y,
         " (skin_ok=", scr_hinge_skin_ok, "); m25 pkts y1=", scr_m25_pkt_y1,
         " ok=", scr_m25_pkt_ok, "; Option A slot x=", disp_pass_scr_x,
         " z=", disp_pass_z, "; finger notches x=", scr_notch_x,
         " h=", scr_notch_h, " ok=", scr_notch_ok));
