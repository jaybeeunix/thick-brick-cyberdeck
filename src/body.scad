// ===========================================================================
// Body shell - v2 (vertical)
//
// Replaces base.scad. The machine is no longer a clamshell: the mainboard and
// battery are stacked face to face and stood on edge, the display hangs on
// the front of that slab from a hinge along its top edge, and the keyboard
// hinges off the bottom and folds down onto the desk.
//
// The display does NOT flip. Its back faces the stack and its glass faces
// forward, in use and folded shut alike; shut, the keyboard tray folds over
// the glass with the keys pointing at it. The top hinge is a service joint -
// it swings the panel clear of the front cover without unplugging the single
// USB-C that carries its power, video and touch.
//
// Coordinate system:
//   X  centred on the case. Matches Framework's mainboard X exactly, so their
//      boss coordinates transfer untranslated.
//   Y  0 at the REAR outer face, increasing FORWARD toward the user.
//   Z  0 at the desk, increasing UP. The board's Framework y maps to z.
//
// Parts:
//   whole          the lot, assembled - for looking at, not printing
//   assembly       whole, plus the display and keyboard in the open pose
//   left / right   printable body halves, split on the centreline
//   cover_left     front cover panels. Their seam is staggered 40 mm off the
//   cover_right      body's, so each one bridges the body's joint.
//   divider        one-piece plate between the board and the pack
//   kickstand      one rear foot. Print two.
//   pwr_cap        recessed top-right power button cap
//   pwr_retainer   front-loading stepped switch retainer plug
//
// Print the body halves lying on their BACK, rear face to the bed: 156 x 137
// of flat first layer, every internal feature opening upward, no support
// needed anywhere in the shell. The cover, divider and kickstand are flat
// plates. Note this also changes which way the layers run through the seam -
// they now stack along Y, so a fastener through the seam would run ACROSS the
// layers rather than along them. v1 ruled horizontal bolts out on exactly
// that grounds; the objection does not transfer.
//
// Covered here: outer shell, intake plenum and standoffs, pack chamber, the
// front-bolted divider with battery/display cable openings and battery cradle,
// cover flange and left display USB-C pass-through, both hinge mounts,
// right-hand stepped expansion-bay pockets and cradle, kickstand tracks, intake
// and exhaust grilles, exhaust duct, keyboard cable channel, top-right recessed
// power button cradle, and centreline split with its spine bar.
// ===========================================================================

include <params.scad>
use <kbd_tray.scad>
use <screen.scad>

part      = "whole";

corner_r  = case_corner_r;
inner_r   = max(corner_r - wall_t, 1.5);
eps       = 0.01;
$fn       = 32;

// Framework's board coordinates -> case (x, z). Their y becomes our z, and
// their x is NEGATED - see the handedness note in params.scad. Copying board
// x across unchanged builds a mirror-image machine.
function mb_g(p) = [mb_cx(p[0]), mb_z(p[1])];

// ---------------------------------------------------------------------------
// Primitives
// ---------------------------------------------------------------------------

// A slab standing in the XZ plane, extruded through Y, with the four XZ
// corners rounded. This is the shape of nearly everything in a vertical case.
module slab(w, z0, z1, y0, y1, r) {
    hull() for (x = [-w/2 + r, w/2 - r], z = [z0 + r, z1 - r])
        translate([x, y0, z]) rotate([-90, 0, 0]) cylinder(h = y1 - y0, r = r);
}

// Rounded slot lying in the XZ plane, bored through Y. Used for the intake.
module slot_y(l, w, t) {
    hull() for (s = [-1, 1])
        translate([s*(l - w)/2, 0, 0]) rotate([-90, 0, 0]) cylinder(h = t, d = w);
}

// Rounded slot lying in the XY plane, bored through Z. Used for the exhaust.
module slot_z(l, w, t) {
    hull() for (s = [-1, 1]) translate([s*(l - w)/2, 0, 0]) cylinder(h = t, d = w);
}

// ---------------------------------------------------------------------------
// Outer form
// ---------------------------------------------------------------------------

module body_slab() { slab(shell_w, 0, body_h, 0, body_t, corner_r); }

// Forward ledge along the bottom, carrying the keyboard hinge. It runs out to
// the folded package's front face, so the closed object is a clean slab and
// the keyboard's front edge is backed by plastic rather than exposed. It is
// also the front half of the machine's foot, and mass down here is mass in
// the one place it helps standing stability.
module ledge() {
    hull() {
        translate([-shell_w/2, body_t - 20, 0]) cube([shell_w, 1, ledge_h]);
        for (x = [-shell_w/2 + corner_r, shell_w/2 - corner_r])
            translate([x, ledge_y1 - corner_r, 0])
                cylinder(h = ledge_h, r = corner_r);
    }
}

// Local thickening above each kickstand slot. Kept strictly interior to the
// outer faces (rooted by boss_sink into rear wall and floor, and 2 mm into
// the front ledge block) to merge cleanly without Z-fighting.
module ks_boss(sx) {
    translate([sx*ks_track_x - ks_track_w/2 - ks_boss_cheek,
               wall_t - boss_sink, wall_t - boss_sink])
        cube([ks_track_w + 2*ks_boss_cheek,
              y_comp + 2.0 - (wall_t - boss_sink),
              ks_boss_h - (wall_t - boss_sink)]);
}

// ---------------------------------------------------------------------------
// Cavities
//
// Nested insets, and the step between each pair is a feature:
//   board chamber   inset to the side rails      -> rails are solid full height
//   pack chamber    inset by the cover flange     -> flange takes cover screws
// ---------------------------------------------------------------------------

// Everything behind the divider plane. Open at the front so the board can go
// in; the rear wall is the structural plate it mounts to.
module board_cav() {
    slab(2*board_cav_x, wall_t, body_h - wall_t, wall_t, y_comp + eps, inner_r);
}

// The pack's own chamber. Stopped short top and bottom as well as inboard, so
// a continuous flange of solid material runs right round the front opening,
// and cut back to y_comp so the separate front-loaded divider seats open into
// board_cav.
module pack_cav() {
    slab(2*pack_cav_x, pack_cav_z[0], pack_cav_z[1],
         y_comp - eps, body_t + eps, 4);
}

// Flush rebated overlap flanges covering the two left (+X) USB-C bay pockets
// (single continuous flange across both bays) and the right (-X) M.2/WiFi
// pocket. Passed clr=0 for cover_plate() and clr=cover_bay_clr for cover_cav().
module cover_bay_flanges(clr = 0, y1 = body_t) {
    lx0 = cover_left_flange_x[0];
    lx1 = cover_left_flange_x[1] + clr;
    translate([(lx0 + lx1)/2, 0, 0])
        slab(lx1 - lx0,
             cover_left_flange_z[0] - clr, cover_left_flange_z[1] + clr,
             body_t - cover_t, y1, cover_bay_r + clr);
    rx0 = cover_wifi_flange_x[0] - clr;
    rx1 = cover_wifi_flange_x[1];
    translate([(rx0 + rx1)/2, 0, 0])
        slab(rx1 - rx0,
             cover_wifi_flange_z[0] - clr, cover_wifi_flange_z[1] + clr,
             body_t - cover_t, y1, cover_bay_r + clr);
}

// Rebate the cover sits down into, so it finishes flush with the front face.
// It starts above the ledge: below that the ledge itself is the front face.
module cover_cav() {
    slab(2*cover_x, cover_z0, cover_z1, body_t - cover_t, body_t + eps, inner_r);
    cover_bay_flanges(cover_bay_clr, body_t + eps);
}

// Pocket through the right-hand rail for the M.2 2230 WiFi card, which hangs
// 25.2 mm past the board's right edge. Open straight through to the front face
// (hidden behind the closed screen) for full M.2 card tilt-in, M2 screw access,
// U.FL coax connection, and overhang-free printing.
module wifi_pocket() {
    cx = (wifi_pocket_x[0] + wifi_pocket_x[1]) / 2;
    w  = wifi_pocket_x[1] - wifi_pocket_x[0];
    translate([cx, 0, 0])
        slab(w, wifi_pocket_z[0], wifi_pocket_z[1],
             wall_t, body_t + eps, wifi_pocket_r);
}

// Thin the left (+X) board_cav inner rail 5 mm outboard below the display
// hinge so a right-angle USB-C cable has extra clearance down the bay channel.
module left_rail_relief() {
    translate([left_rail_thin_x[0], wall_t, left_rail_thin_z[0]])
        cube([left_rail_thin_x[1] - left_rail_thin_x[0],
              y_comp + eps - wall_t,
              left_rail_thin_z[1] - left_rail_thin_z[0]]);
}

// Front-open rounded pockets into the left rail (+X) for the two internal
// USB-C connectors (keyboard lower, display upper), giving 23.55 mm clear
// past the mainboard edge while staying hidden behind the closed screen.
module left_bay_pockets() {
    cx = (left_bay_pocket_x[0] + left_bay_pocket_x[1]) / 2;
    w  = left_bay_pocket_x[1] - left_bay_pocket_x[0];
    for (zr = left_bay_pocket_z)
        translate([cx, 0, 0])
            slab(w, zr[0], zr[1], wall_t, body_t + eps, left_bay_pocket_r);
}

// Connected rear-open step through the right-hand rail (-X) feeding the two
// close inboard Expansion Card guides (which also open to the rear face behind
// the cards via right_bay_rear_cut()): one continuous outer alcove carried
// through the rear face (y = 0) while preserving the 8.8 mm front rail beam,
// swept around top, front-beam (left), and bottom edges with a continuous
// 1.5 mm inner concave + 3.0 mm outer convex fillet and 3.0 mm YZ corner arcs.
function _bay_well_yz_ring(d, nc) =
    let(
        yc     = bay_well_y1 - bay_well_r_y,
        zc_bot = bay_well_z0 + bay_well_r_y,
        zc_top = bay_well_z1 - bay_well_r_y,
        r      = bay_well_r_y + d
    )
    concat(
        [[bay_well_y0 - 1.0, bay_well_z0 - d]],
        [for (k = [0 : nc]) let(a = -90 + 90 * k / nc) [yc + r * cos(a), zc_bot + r * sin(a)]],
        [for (k = [0 : nc]) let(a = 90 * k / nc) [yc + r * cos(a), zc_top + r * sin(a)]],
        [[bay_well_y0 - 1.0, bay_well_z1 + d]]
    );

module right_bay_well() {
    x_out = -shell_w/2;
    x_in  = -bay_step_x;
    no    = 12;
    ni    = 8;
    nc    = 12;
    x_slices = concat(
        [[x_out - 1.0, bay_well_r_out]],
        bay_well_r_out > 0
        ? [for (i = [0 : no])
               let(a = 90 * i / no)
               [x_out + bay_well_r_out * (1 - cos(a)), bay_well_r_out * (1 - sin(a))]]
        : [[x_out, 0]],
        bay_well_r_in > 0
        ? [for (i = [0 : ni])
               let(a = 90 * i / ni)
               [x_in - bay_well_r_in + bay_well_r_in * sin(a), -bay_well_r_in * (1 - cos(a))]]
        : [[x_in, 0]]
    );
    S = len(x_slices);
    M = 2 * nc + 4;
    pts = [
        for (s = x_slices)
            for (p = _bay_well_yz_ring(s[1], nc)) [s[0], p[0], p[1]]
    ];
    side_faces = [
        for (j = [0 : S - 2])
            let(b0 = j * M, b1 = (j + 1) * M)
            for (i = [0 : M - 1])
                let(ni_ = (i + 1) % M)
                each [
                    [b0 + i, b1 + i, b1 + ni_],
                    [b0 + i, b1 + ni_, b0 + ni_]
                ]
    ];
    left_cap = [for (k = [1 : M - 2]) [0, k, k + 1]];
    right_cap = [
        let(b = (S - 1) * M)
        for (k = [1 : M - 2]) [b, b + k + 1, b + k]
    ];
    polyhedron(
        points    = pts,
        faces     = concat(side_faces, left_cap, right_cap),
        convexity = 4
    );
}

// Rear-open window behind each right expansion bay (y = 0..bay_guide_y0),
// open on -X into right_bay_well() and rounded on the +X inboard corners,
// stopping at -bay_rear_open_x0 for the full height while extending the
// middle half (bay_rear_grip_z) further inboard to -bay_rear_grip_x0 (-115.92,
// flush with the inner card face) for a fingertip extraction grip.
module right_bay_rear_cut(z_c) {
    r  = bay_rear_open_r;
    x0 = -bay_step_x - eps;
    x1 = -bay_rear_open_x0 - r;
    z0 = z_c - bay_guide_z/2;
    z1 = z_c + bay_guide_z/2;
    h  = bay_guide_y0 + 2*eps;
    hull() {
        translate([x0, -eps, z0])
            cube([x1 - x0, h, z1 - z0]);
        for (zc = [z0 + r, z1 - r])
            translate([x1, -eps, zc]) rotate([-90, 0, 0])
                cylinder(h = h, r = r, $fn = 32);
    }
    gr  = bay_rear_grip_r;
    gx0 = -bay_rear_open_x0 - 1.0;
    gx1 = -bay_rear_grip_x0 - gr;
    gz0 = z_c - bay_rear_grip_z/2;
    gz1 = z_c + bay_rear_grip_z/2;
    hull() {
        translate([gx0, -eps, gz0])
            cube([gx1 - gx0, h, gz1 - gz0]);
        for (zc = [gz0 + gr, gz1 - gr])
            translate([gx1, -eps, zc]) rotate([-90, 0, 0])
                cylinder(h = h, r = gr, $fn = 32);
    }
}

module right_bay_pockets() {
    for (z_c = bay_z) {
        translate([-bay_step_x - eps, bay_guide_y0, z_c - bay_guide_z/2])
            cube([bay_step_x - board_cav_x + 2*eps,
                  bay_guide_y1 - bay_guide_y0, bay_guide_z]);
        if (bay_rear_open) right_bay_rear_cut(z_c);
    }
    right_bay_well();
}

// Keyboard cable channel. Full-length open-top trench in the left base
// (y = 2.40..78.89, z = kbd_cable_z0..ledge_h), keeping both rear (y = 0..2.40)
// and front (y = 78.89..81.29) base walls sealed at wall_t = 2.40 mm, plus an
// inset upper flange notch (x = 104.5..cover_x) into pack_cav/board_cav so
// a pre-terminated right-angle USB-C cable drops straight from the tray and
// never pinches when folded closed while keeping full wall_t around (100, 17.75).
module kbd_cable_channel() {
    z_bot = kbd_cable_z0;
    fw_x0 = cable_x - kbd_cable_w/2;
    fl_x0 = max(fw_x0, 100.0 + cover_insert_od/2 + wall_t);
    fl_w  = cover_x - fl_x0;
    translate([fw_x0, kbd_cable_y[0], z_bot])
        cube([kbd_cable_w, kbd_cable_y[1] - kbd_cable_y[0],
              ledge_h - z_bot + eps]);
    translate([fl_x0, wall_t, ledge_h - eps])
        cube([fl_w, body_t - wall_t + eps, pack_cav_z[0] + 0.5 - (ledge_h - eps)]);
}

// Clearance for the keyboard tray to swing down past the ledge, and the
// pocket the hinge knuckle sits in.
module kbd_swing_relief() {
    w = kbd_hinge_span_axis + 2*clr_slip;
    for (sx = [-1, 1])
        translate([kbd_hinge_cx_s(sx) - w/2, kbd_hinge_y, kbd_hinge_z])
            rotate([0, 90, 0])
                cylinder(h = w, r = kbd_swing_r, $fn = 48);
}

// Helper for symmetric +/-X rail pockets and cover notches.
module sx_box(xr, y0, y1, z0, z1, sx) {
    translate([sx > 0 ? xr[0] : -xr[1], y0, z0])
        cube([xr[1] - xr[0], y1 - y0, z1 - z0]);
}

function scr_land_y_s(sx) = (sx > 0) ? scr_land_y_l : scr_land_y_r;

// Display hinge pocket: three-zone stepped pocket traced from the STEP.
//   1. Shallow flange shoulder recess locating BASE_BRK against a shoulder.
//   2. Narrow rivet-arm relief along the outboard edge.
//   3. Full-span knuckle & barrel swing clearance (0..165.8 deg).
module scr_land_pocket(sx) {
    sx_box(scr_flange_x, scr_land_y_s(sx), body_t + eps,
           scr_flange_z[0], scr_flange_z[1], sx);
    sx_box(scr_arm_x, scr_arm_y0, body_t + eps,
           scr_arm_z[0], scr_arm_z[1], sx);
    sx_box(scr_knuckle_x, scr_knuckle_y0, body_t + eps,
           scr_knuckle_z0, body_h + eps, sx);
    sx_box(scr_knuckle_x, scr_shaft_y0, body_t + eps,
           scr_shaft_z0, body_h + eps, sx);
}

// ---------------------------------------------------------------------------
// Internal structure
// ---------------------------------------------------------------------------

// Mainboard standoffs, now horizontal: they stand off the rear wall and carry
// the board vertically. Framework's own profile is copied unchanged - a
// pillar, then a short spigot that enters the PCB hole and locates the board,
// so the screws are not what holds it in position. Their length is the intake
// plenum depth, which is the one dimension back here that is not negotiable.
// boss_sink: the boss roots 0.6 mm INTO the rear wall rather than starting
// flush with its inner face. Flush is a coincident-face union, which CGAL
// resolves as a touching-but-separate volume - the bosses come out as five
// loose cylinders rattling around inside a hollow shell, and the STL is still
// "simple" so nothing complains. tools/stl_shells.py is what catches it.
boss_sink = 0.6;

module mb_boss(p) {
    h_pillar = mb_boss_h + boss_sink;
    h_spigot = h_pillar + mb_boss_spigot_h;
    translate([p[0], wall_t - boss_sink, p[1]]) rotate([-90, 0, 0]) difference() {
        union() {
            cylinder(h = h_pillar, d = mb_boss_od);
            cylinder(h = h_spigot, d = mb_boss_spigot_d);
        }
        translate([0, 0, h_spigot - hinge_insert_len])
            cylinder(h = hinge_insert_len + eps, d = mb_insert_bore, $fn = 24);
    }
}

// M.2 2230 WiFi card boss: flat-topped (no spigot) and 1.49 mm proud of the
// PCB top face per tray.scad, bored for an M2 screw.
module wifi_boss_mod(p) {
    h = wifi_boss_h + boss_sink;
    translate([p[0], wall_t - boss_sink, p[1]]) rotate([-90, 0, 0]) difference() {
        cylinder(h = h, d = wifi_boss_od);
        translate([0, 0, h - wifi_boss_bore_d])
            cylinder(h = wifi_boss_bore_d + eps, d = wifi_boss_bore, $fn = 24);
    }
}

module mb_standoffs() {
    for (b = mb_bosses) mb_boss(mb_g(b));
    wifi_boss_mod(mb_g([wifi_boss[0], wifi_boss[1]]));
}

// Integral stop pads in board_cav supporting the front-loaded divider.
module div_stop_pads() {
    for (xr = div_pad_bot_x)
        translate([xr[0], wall_t - boss_sink, div_pad_bot_z[0] - boss_sink])
            cube([xr[1] - xr[0], y_comp - (wall_t - boss_sink),
                  div_pad_bot_z[1] - (div_pad_bot_z[0] - boss_sink)]);
    for (xr = div_pad_top_x)
        translate([xr[0], wall_t - boss_sink, div_pad_top_z[0]])
            cube([xr[1] - xr[0], y_comp - (wall_t - boss_sink),
                  div_pad_top_z[1] - div_pad_top_z[0]]);
    translate([div_pad_mid_x[0], wall_t - boss_sink, div_pad_top_z[0]])
        cube([div_pad_mid_x[1] - div_pad_mid_x[0], y_comp - (wall_t - boss_sink),
              div_pad_top_z[1] - div_pad_top_z[0]]);
}

module div_bores() {
    for (p = div_screw_xz)
        translate([p[0], y_comp + eps, p[1]]) rotate([90, 0, 0])
            cylinder(h = div_insert_len + eps, d = div_insert_od, $fn = 24);
}

// Inboard support cradle extending from the right rail into board_cav (open
// on +Y for easy card seating and support-free printing).
module right_bay_cradle() {
    difference() {
        translate([-board_cav_x - boss_sink, wall_t - boss_sink, bay_cradle_z0])
            cube([board_cav_x + boss_sink - bay_cradle_x0,
                  bay_cradle_y1 - (wall_t - boss_sink),
                  bay_cradle_z1 - bay_cradle_z0]);
        for (z_c = bay_z)
            translate([-board_cav_x - boss_sink - eps, bay_guide_y0,
                       z_c - bay_guide_z/2])
                cube([board_cav_x + boss_sink - bay_cradle_x0 + 2*eps,
                      bay_cradle_y1 + eps - bay_guide_y0, bay_guide_z]);
    }
}

// Tapered expansion-card alignment rails on top & bottom walls of both right
// bays (4 rails). Added after right_bay_pockets() so each rail runs continuously
// across both the side rail (x = -144.5..-129.0) and inboard cradle (-129..-122).
module right_bay_rail_one() {
    L = bay_rail_x[1] - bay_rail_x[0];
    intersection() {
        // YZ 45-deg support-free profile extruded along X
        translate([-bay_rail_x[1], 0, 0]) rotate([90, 0, 90])
            linear_extrude(height = L)
                polygon(points = [
                    [bay_rail_y0,     -boss_sink],
                    [bay_rail_y0,      0],
                    [bay_rail_y_tip0,  bay_rail_protrude],
                    [bay_rail_y1,      bay_rail_protrude],
                    [bay_rail_y1,     -boss_sink]
                ]);
        // XZ trapezoidal taper prism extruded across Y (lead-in ramps at both ends)
        translate([0, bay_rail_y0 - 1.0, 0]) rotate([-90, 0, 0])
            linear_extrude(height = bay_rail_y1 - bay_rail_y0 + 2.0)
                polygon(points = [
                    [-bay_rail_x[1],                  boss_sink],
                    [-bay_rail_x[1],                  0],
                    [-bay_rail_x[1] + bay_rail_taper, -bay_rail_protrude],
                    [-bay_rail_x[0] - bay_rail_taper, -bay_rail_protrude],
                    [-bay_rail_x[0],                  0],
                    [-bay_rail_x[0],                  boss_sink]
                ]);
    }
}

module right_bay_rails() {
    for (z_c = bay_z, sz = [-1, 1])
        translate([0, 0, z_c + sz * bay_guide_z/2])
            mirror([0, 0, (sz > 0) ? 1 : 0])
                right_bay_rail_one();
}

// Exhaust duct walls and rear-plenum recirculation baffle above the outlets.
module exhaust_duct() {
    for (xr = [duct_x_lo, duct_x_hi])
        translate([xr[0], wall_t - boss_sink, duct_z0])
            cube([xr[1] - xr[0], y_comp - (wall_t - boss_sink),
                  body_h - wall_t + boss_sink - duct_z0]);
    translate([duct_x_lo[1] - eps, wall_t - boss_sink, duct_z0])
        cube([duct_x_hi[0] - duct_x_lo[1] + 2*eps,
              duct_rear_y1 - (wall_t - boss_sink), wall_t]);
}

// Top-right power button cradle rooted into rear wall, top wall, and top flange.
module pwr_cradle() {
    translate([pwr_x - pwr_cradle_w/2, wall_t - boss_sink, pwr_backstop_z0])
        cube([pwr_cradle_w, y_comp - (wall_t - boss_sink),
              body_h - wall_t + boss_sink - pwr_backstop_z0]);
    translate([pwr_x - pwr_cradle_w/2, y_comp - eps, pack_cav_z[1]])
        cube([pwr_cradle_w, boss_sink + eps,
              body_h - wall_t + boss_sink - pack_cav_z[1]]);
}

// Recessed top button bore, cap loading/brim channel, 6x6x5 switch pocket,
// front loading channel, and continuous central lead slot behind cover_right.
module pwr_cutouts() {
    top_in_z = body_h - wall_t;
    y_cov0   = body_t - cover_t;
    translate([pwr_x, pwr_y, top_in_z - eps])
        cylinder(h = wall_t + 2*eps, d = pwr_bore_d, $fn = 36);
    translate([pwr_x, pwr_y, body_h - pwr_chamf])
        cylinder(h = pwr_chamf + eps, d1 = pwr_bore_d,
                 d2 = pwr_bore_d + 2*(pwr_chamf + eps), $fn = 36);
    translate([pwr_x - pwr_chan_w/2, pwr_y - pwr_chan_w/2, pwr_brim_floor_z])
        cube([pwr_chan_w, y_cov0 + eps - (pwr_y - pwr_chan_w/2),
              top_in_z + eps - pwr_brim_floor_z]);
    translate([pwr_x - pwr_pkt_w/2, pwr_y - pwr_pkt_w/2, pwr_sw_z0])
        cube([pwr_pkt_w, pwr_pkt_w + eps, pwr_brim_floor_z + eps - pwr_sw_z0]);
    translate([pwr_x - pwr_chan_w/2, pwr_y + pwr_pkt_w/2, pwr_sw_z0])
        cube([pwr_chan_w, y_cov0 + eps - (pwr_y + pwr_pkt_w/2),
              pwr_brim_floor_z + eps - pwr_sw_z0]);
    translate([pwr_x - pwr_lead_w/2, pwr_lead_y0, pwr_backstop_z0 - eps])
        cube([pwr_lead_w, y_cov0 + eps - pwr_lead_y0,
              pwr_sw_z0 + eps - (pwr_backstop_z0 - eps)]);
}

// Heat-set inserts for the front cover, bored back into the flange.
module cover_bores() {
    for (p = cover_screw_xz)
        translate([p[0], body_t - cover_t + eps, p[1]]) rotate([90, 0, 0])
            cylinder(h = cover_insert_len + eps, d = cover_insert_od, $fn = 24);
}

// ---------------------------------------------------------------------------
// Hinge mounts
//
// Both brackets land on the solid side rails - the full-height columns left
// over once the pack, its clearance and the cover flange have taken their
// share of the width. That is the single biggest dividend of folding the pack
// over the board: in v1 the keyboard occupied this width and the hinge mounts
// had nowhere to go that was not already spoken for.
//
// The bolt pattern itself is DXF-extracted and trustworthy (see params): four
// features on a 19.5 mm span at 5.5 / 8.5 / 5.5, the third a slot. Both
// STEP files, the physical 4.0 kg hinge kit, and the printed coupon confirm
// that BASE_BRK stands vertically near the front face with this bolt row
// running along X at scr_land_z, 18.55 mm below the pivot axis.
// ---------------------------------------------------------------------------
// Display inserts: bored back along -Y from the land, four in a row along x.
module scr_land_bores(sx) {
    for (i = [0 : hinge_base_holes - 1])
        translate([sx*(hinge_row_x0 + hinge_base_xs[i]),
                   scr_land_y_s(sx) + eps, scr_land_z])
            rotate([90, 0, 0])
                cylinder(h = scr_insert_len + eps, d = hinge_insert_od,
                         $fn = 24);
}

// Keyboard hinge: the TAODAN's base leaf lies in a 3.575 mm recess (2.075 half-gap
// + 1.5 leaf) in the ledge top, extending back from the axis at the ledge's
// front edge, so the folded tray can still sit flat on the ledge. Its two M3
// holes run fore-aft at 10 and 20 from the axis - perpendicular to the axis,
// the opposite of the Framework bracket, which is why this gets its own mount.
// Leaf recess, only as wide as the leaf and offset to where the leaf sits
// along the axis. The knuckle, which spans the full 18, gets its own relief
// in kbd_swing_relief.
// Mirror-symmetric: the hinges are a mirrored L/R pair, so the two base
// leaves sit at mirrored positions and the bores must too. An earlier version
// had an extra sx in here, which put them at +137 and -146 - mirrored in
// name only, and it would have shown up as one hinge refusing to line up.
function kbd_leaf_x(sx)  = sx * kbd_leaf_cx;
function kbd_hinge_cx_s(sx) = sx * kbd_hinge_cx;

module kbd_leaf_recess(sx) {
    w = kbd_hinge_leaf[1] + 2*clr_slip;
    translate([kbd_leaf_x(sx) - w/2, kbd_recess_y[0], kbd_recess_z])
        cube([w, kbd_recess_y[1] - kbd_recess_y[0] + eps,
              ledge_h - kbd_recess_z + eps]);
}

module kbd_pad_bores(sx) {
    for (y = kbd_bore_y)
        translate([kbd_leaf_x(sx), y, kbd_recess_z - kbd_hinge_insert_len])
            cylinder(h = kbd_hinge_insert_len + eps, d = kbd_hinge_insert_od,
                     $fn = 24);
}

module hinge_mount_bores() {
    for (sx = [-1, 1]) {
        scr_land_bores(sx);
        if (kbd_hinge_known) { kbd_leaf_recess(sx); kbd_pad_bores(sx); }
    }
}

// ---------------------------------------------------------------------------
// Split joint - see the long note in params.scad. One steel bar in the ledge,
// two top Ø3.0 dowel pins (top cover rail + centre divider pad), the divider
// plate across the middle, and the staggered cover across the front.
// ---------------------------------------------------------------------------
module spine_bot() {
    translate([-spine_span/2, spine_bot_y[0], spine_bot_z[0]])
        cube([spine_span, spine_slot[0] + spine_clr, spine_slot[1] + spine_clr]);
}

module body_dowel_bores() {
    for (yz = body_dowel_yz)
        translate([-body_dowel_span/2, yz[0], yz[1]]) rotate([0, 90, 0])
            cylinder(h = body_dowel_span, d = body_dowel_d, $fn = 24);
}

// ---------------------------------------------------------------------------
// Kickstand slots, in the UNDERSIDE. Stowed the foot lies flush here; swung
// 180 deg it lies flat on the desk behind. See the note in params for why it
// is not on the rear face.
// ---------------------------------------------------------------------------
module ks_slot(sx) {
    translate([sx*ks_track_x - ks_track_w/2, -eps, -eps])
        cube([ks_track_w, ks_slot_y1 + eps, ks_track_d + eps]);
}

// Pin bore: open through the inboard cheek into board_cav for pin insertion,
// blind ks_pin_blind mm deep into the outboard cheek.
module ks_pin_bore(sx) {
    x_in  = ks_track_x - ks_track_w/2 - ks_boss_cheek - 1.0;
    x_out = ks_track_x + ks_track_w/2 + ks_pin_blind;
    x0    = (sx > 0) ? x_in : -x_out;
    translate([x0, ks_pivot_y, ks_pivot_z]) rotate([0, 90, 0])
        cylinder(h = x_out - x_in, d = ks_rod_d + clr_hinge, $fn = 24);
}

// Tight-fit magnet pocket in the slot ceiling (y = ks_mag_y, upward into solid ledge).
module ks_mag_pocket(sx) {
    translate([sx*ks_track_x, ks_mag_y, ks_track_d - eps])
        cylinder(h = ks_mag_bore_h + eps, d = ks_mag_bore_d, $fn = 36);
}

// Concave finger pull depression ahead of each kickstand slot (19.2..43.6 deg
// slope in +Y print orientation -> support-free).
module ks_pull_notch(sx) {
    y0 = ks_slot_y1;
    y1 = ks_slot_y1 + ks_pull_len;
    z1 = ks_pull_d;
    dy = y1 - y0;
    dz = -z1;
    L  = norm([dy, dz]);
    h  = sqrt(ks_pull_r*ks_pull_r - (L/2)*(L/2));
    cy = (y0 + y1)/2 + h * (dz / L);
    cz = z1/2        + h * (-dy / L);
    translate([sx*ks_track_x - ks_track_w/2, 0, 0])
        rotate([90, 0, 90])
            linear_extrude(ks_track_w)
                intersection() {
                    translate([y0 - eps, -eps])
                        square([ks_pull_len + 2*eps, z1 + eps]);
                    translate([cy, cz])
                        circle(r = ks_pull_r, $fn = 96);
                }
}

// ---------------------------------------------------------------------------
// Vents
// ---------------------------------------------------------------------------
// Intake, over the whole board: the plenum behind it is one shared volume.
module vents_rear() {
    w  = vent_rear_x[1] - vent_rear_x[0];
    nx = floor(w / vent_pitch[0]);
    nz = floor((vent_rear_z[1] - vent_rear_z[0]) / vent_pitch[1]);
    x0 = vent_rear_x[0] + (w - nx*vent_pitch[0])/2;
    for (i = [0 : nx - 1], j = [0 : nz - 1])
        translate([x0 + (i + 0.5)*vent_pitch[0], -eps,
                   vent_rear_z[0] + (j + 0.5)*vent_pitch[1]])
            slot_y(vent_slot_l, vent_slot_w, wall_t + 2*eps);
}

// Exhaust, matching the three 19.2 mm outlets inside the duct walls.
module vents_top() {
    pitch = exh_slot_w + exh_rib;
    for (i = [0 : exh_slot_n - 1], y = [6.5, 12.0])
        translate([vent_top_x[0] + exh_slot_w/2 + i*pitch,
                   y, body_h - wall_t - eps])
            slot_z(exh_slot_w, vent_slot_w, wall_t + 2*eps);
}

// ---------------------------------------------------------------------------
// Separate printed parts
// ---------------------------------------------------------------------------

// Front cover. Also the surface the display lands on when folded shut, so the
// screws are countersunk - a proud screw head against the panel's back is a
// scratch waiting to happen. Top-outer corners notch round the hinge barrel;
// left cover carries the Option A display USB-C pass-through notch.
module cover_plate() {
    dw = disp_pass_x[1] - disp_pass_x[0];
    dx = (disp_pass_x[0] + disp_pass_x[1])/2;
    difference() {
        union() {
            slab(2*cover_x, cover_z0, cover_z1, body_t - cover_t, body_t, inner_r);
            cover_bay_flanges(0, body_t);
        }
        for (p = cover_screw_xz) {
            translate([p[0], body_t - cover_t - eps, p[1]]) rotate([-90, 0, 0])
                cylinder(h = cover_t + 2*eps, d = cover_screw + clr_slip,
                         $fn = 24);
            translate([p[0], body_t - 1.7, p[1]]) rotate([-90, 0, 0])
                cylinder(h = 1.7 + eps, d1 = cover_screw + clr_slip,
                         d2 = 2*cover_screw, $fn = 24);
        }
        for (sx = [-1, 1])
            sx_box([scr_knuckle_x[0], cover_x + 1.0], body_t - cover_t - eps,
                   body_t + eps, scr_shaft_z0, body_h + eps, sx);
        hull() {
            translate([dx, body_t - cover_t - eps, disp_pass_z[0] + dw/2])
                rotate([-90, 0, 0])
                    cylinder(h = cover_t + 2*eps, d = dw, $fn = 32);
            translate([disp_pass_x[0], body_t - cover_t - eps, scr_shaft_z0 + 1.0])
                cube([dw, cover_t + 2*eps, 1.0]);
        }
        translate([emerg_pwr_cx, body_t - cover_t - eps, emerg_pwr_cz]) rotate([-90, 0, 0])
            cylinder(h = cover_t + 2*eps, d = emerg_pwr_d, $fn = 24);
        translate([emerg_pwr_cx, body_t - emerg_pwr_cov_ch, emerg_pwr_cz]) rotate([-90, 0, 0])
            cylinder(h = emerg_pwr_cov_ch + eps, d1 = emerg_pwr_d,
                     d2 = emerg_pwr_d + 2*(emerg_pwr_cov_ch + eps), $fn = 24);
    }
}

module cover(side) {
    intersection() {
        cover_plate();
        translate([(side == "left") ? cover_seam_x : cover_seam_x - shell_w,
                   -eps, -eps])
            cube([shell_w, closed_t, body_h + 2*eps]);
    }
}

// Divider. Front-loaded onto integral stop pads after the board is installed,
// carrying an open bottom-left battery cable notch, top-left Option A display
// cable notch, emergency onboard power switch guide boss, and battery cradle rails.
module divider() {
    difference() {
        union() {
            slab(div_w, div_z0, div_z0 + div_h, y_comp, y_bat0, 4);
            for (seg = bat_cradle_hi_segs)
                translate([seg[0], y_bat0 - 0.5, bat_cradle_hi_z[0]])
                    cube([seg[1] - seg[0], bat_cradle_h + 0.5,
                          bat_cradle_hi_z[1] - bat_cradle_hi_z[0]]);
            for (seg = bat_cradle_lo_segs)
                translate([seg[0], y_bat0 - 0.5, bat_cradle_lo_z[0]])
                    cube([seg[1] - seg[0], bat_cradle_h + 0.5,
                          bat_cradle_lo_z[1] - bat_cradle_lo_z[0]]);
            translate([emerg_pwr_cx, y_bat0 - 0.5, emerg_pwr_cz]) rotate([-90, 0, 0])
                cylinder(h = emerg_pwr_boss_h + 0.5, d = emerg_pwr_boss_od, $fn = 36);
        }
        hull() {
            translate([div_bat_slot_x[0] + div_bat_notch_r, y_comp - eps,
                       div_bat_slot_z[1] - div_bat_notch_r])
                rotate([-90, 0, 0])
                    cylinder(h = bat_divider_t + 2*eps, r = div_bat_notch_r, $fn = 24);
            translate([div_bat_slot_x[0], y_comp - eps, div_bat_slot_z[0]])
                cube([div_bat_slot_x[1] - div_bat_slot_x[0], bat_divider_t + 2*eps, 1.0]);
            translate([div_bat_slot_x[1] - 1.0, y_comp - eps, div_bat_slot_z[0]])
                cube([1.0, bat_divider_t + 2*eps, div_bat_slot_z[1] - div_bat_slot_z[0]]);
        }
        translate([disp_div_notch_x[0], y_comp - eps, disp_div_notch_z[0]])
            cube([disp_div_notch_x[1] - disp_div_notch_x[0],
                  bat_divider_t + 2*eps,
                  disp_div_notch_z[1] - disp_div_notch_z[0]]);
        translate([emerg_pwr_cx, y_comp - eps, emerg_pwr_cz]) rotate([-90, 0, 0])
            cylinder(h = bat_divider_t + emerg_pwr_boss_h + 2*eps, d = emerg_pwr_d, $fn = 24);
        translate([emerg_pwr_cx, y_bat0 + emerg_pwr_boss_h - emerg_pwr_funnel, emerg_pwr_cz])
            rotate([-90, 0, 0])
                cylinder(h = emerg_pwr_funnel + eps, d1 = emerg_pwr_d,
                         d2 = emerg_pwr_d + 2*(emerg_pwr_funnel + eps), $fn = 32);
        for (p = div_screw_xz) {
            translate([p[0], y_comp - eps, p[1]]) rotate([-90, 0, 0])
                cylinder(h = bat_divider_t + 2*eps, d = div_screw + clr_slip,
                         $fn = 24);
            translate([p[0], y_bat0 - 1.5, p[1]]) rotate([-90, 0, 0])
                cylinder(h = 1.5 + eps, d1 = div_screw + clr_slip,
                         d2 = 2*div_screw, $fn = 24);
        }
    }
}

// One kickstand foot. kickstand_local is in case coordinates (X pivot axis,
// leg running along +Y, tip with fingernail grab lip at z_lo and tight-fit
// magnet pocket at z_hi); kickstand() lies on its side for printing.
module kickstand_local() {
    r_hi  = (ks_leg_t - ks_pull_d) / 2;
    r_lip = 0.8;
    r_in  = 0.8;
    y_tip = ks_leg_len;
    z_lo  = -ks_leg_t/2;
    z_hi  =  ks_leg_t/2;
    z_lip = z_lo + ks_grab_lip_t;
    z_not = z_lo + ks_pull_d;
    difference() {
        rotate([90, 0, 90])
            linear_extrude(ks_leg_w, center = true)
                difference() {
                    hull() {
                        circle(r = ks_leg_t/2, $fn = 32);
                        translate([y_tip - r_hi, z_hi - r_hi]) circle(r = r_hi, $fn = 24);
                        translate([y_tip - r_lip, z_lo + r_lip]) circle(r = r_lip, $fn = 24);
                    }
                    hull() {
                        translate([y_tip - ks_grab_depth + r_in, z_lip + r_in]) circle(r = r_in, $fn = 16);
                        translate([y_tip - ks_grab_depth + r_in, z_not - r_in]) circle(r = r_in, $fn = 16);
                        translate([y_tip + 1.0, z_lip]) square([1.0, z_not - z_lip]);
                    }
                }
        rotate([0, 90, 0])
            cylinder(h = ks_leg_w + 2*eps, d = ks_rod_d + clr_slip,
                     center = true, $fn = 24);
        translate([0, ks_mag_y - ks_pivot_y, z_hi - ks_mag_bore_h])
            cylinder(h = ks_mag_bore_h + eps, d = ks_mag_bore_d, $fn = 36);
    }
}

module kickstand() {
    translate([0, 0, ks_leg_w/2]) rotate([0, -90, 0]) kickstand_local();
}

// Printed recessed power button cap (in case coordinates; prints flat on brim).
module pwr_cap_local() {
    translate([pwr_x, pwr_y, pwr_cap_brim_z0]) {
        cylinder(h = pwr_cap_brim_h, d = pwr_cap_brim_d, $fn = 36);
        cylinder(h = pwr_cap_h - 0.4, d = pwr_cap_d, $fn = 36);
        translate([0, 0, pwr_cap_h - 0.4])
            cylinder(h = 0.4, d1 = pwr_cap_d, d2 = pwr_cap_d - 0.8, $fn = 36);
    }
}
module pwr_cap() {
    translate([-pwr_x, -pwr_y, -pwr_cap_brim_z0]) pwr_cap_local();
}

// Front-loading stepped retainer plug trapping the 6x6x5 switch behind cover_right.
// Prints standing on its flat front face (y = pwr_ret_y1 -> z = 0) with zero overhangs;
// four tapered side friction ribs grip the 8.40 mm channel walls and a top-front
// (cap-side) inward hook recess lets a small flathead or tweezers pull it straight out (+Y).
module pwr_ret_rib(sx, zc) {
    x_wall = pwr_x + sx * pwr_ret_w/2;
    x_in   = x_wall - sx * boss_sink;
    x_out  = x_wall + sx * pwr_ret_rib_h;
    hull() {
        translate([min(x_in, x_wall), pwr_ret_rib_y0, zc - pwr_ret_rib_w/2])
            cube([boss_sink, pwr_ret_rib_y1 - pwr_ret_rib_y0, pwr_ret_rib_w]);
        translate([min(x_in, x_out), pwr_ret_rib_y0 + pwr_ret_rib_lead,
                   zc - pwr_ret_rib_flat/2])
            cube([boss_sink + pwr_ret_rib_h,
                  pwr_ret_rib_y1 - pwr_ret_rib_y0 - pwr_ret_rib_lead - pwr_ret_rib_tail,
                  pwr_ret_rib_flat]);
    }
}

// Support-free top-front (cap-side) inward hook recess for +Y pull-out away
// from the switch/cap combo (45-deg rear ramp when printed on y = pwr_ret_y1).
module pwr_ret_pull_pocket() {
    z_mouth = pwr_ret_z1 - pwr_ret_pull_mouth;
    z_floor = z_mouth - pwr_ret_pull_hook;
    y_lip   = pwr_ret_y1 - pwr_ret_pull_lip;
    y_back  = y_lip - pwr_ret_pull_gap;
    y_ramp  = y_back - (pwr_ret_z1 - z_floor);
    translate([pwr_x - pwr_ret_pull_w/2, 0, 0]) rotate([90, 0, 90])
        linear_extrude(pwr_ret_pull_w)
            polygon(points = [
                [pwr_ret_y1 + eps, pwr_ret_z1 + eps],
                [pwr_ret_y1 + eps, z_mouth],
                [y_lip,            z_mouth],
                [y_lip,            z_floor],
                [y_back,           z_floor],
                [y_ramp,           pwr_ret_z1 + eps]
            ]);
}

module pwr_retainer_local() {
    difference() {
        union() {
            translate([pwr_x - pwr_ret_w/2, pwr_ret_y0_lo, pwr_ret_z0])
                cube([pwr_ret_w, pwr_ret_y1 - pwr_ret_y0_lo,
                      pwr_ret_z_mid - pwr_ret_z0 + eps]);
            translate([pwr_x - pwr_ret_w/2, pwr_ret_y0_hi, pwr_ret_z_mid])
                cube([pwr_ret_w, pwr_ret_y1 - pwr_ret_y0_hi,
                      pwr_ret_z1 - pwr_ret_z_mid]);
            for (sx = [-1, 1], zc = pwr_ret_rib_zs)
                pwr_ret_rib(sx, zc);
        }
        pwr_ret_pull_pocket();
    }
}
module pwr_retainer() {
    rotate([-90, 0, 0])
        translate([-pwr_x, -pwr_ret_y1, -(pwr_ret_z0 + pwr_ret_z1)/2])
            pwr_retainer_local();
}

// ---------------------------------------------------------------------------

// "left" and "right" are AS THE MACHINE FACES YOU, matching the convention
// in params.scad - so the left half is the one at case +x. Naming these the
// other way round, by the sign of the model's x axis, would hand you a part
// labelled "left" that goes on the right. The assembly check: the left half
// carries the keyboard cable channel, the right half carries the M.2 pocket.
module half_keep(side) {
    translate([(side == "left") ? 0 : -shell_w, -eps, -eps])
        cube([shell_w, closed_t + 2*eps, body_h + 2*eps]);
}

module body_whole() {
    union() {
        difference() {
            union() {
                difference() {
                    union() { body_slab(); ledge(); }
                    board_cav();
                    wifi_pocket();
                    left_rail_relief();
                    left_bay_pockets();
                    pack_cav();
                    cover_cav();
                    kbd_swing_relief();
                    kbd_cable_channel();
                    for (sx = [-1, 1]) scr_land_pocket(sx);
                }
                mb_standoffs();
                div_stop_pads();
                exhaust_duct();
                pwr_cradle();
                if (bay_cut_external) right_bay_cradle();
                for (sx = [-1, 1]) ks_boss(sx);
            }
            cover_bores();
            pwr_cutouts();
            div_bores();
            hinge_mount_bores();
            spine_bot();
            body_dowel_bores();
            if (bay_cut_external) right_bay_pockets();
            for (sx = [-1, 1]) { ks_slot(sx); ks_pin_bore(sx); ks_mag_pocket(sx); ks_pull_notch(sx); }
            if (vents) { vents_rear(); vents_top(); }
        }
        if (bay_cut_external) right_bay_rails();
    }
}

// --- Pose check ------------------------------------------------------------
// Both leaves (real screen housing and real keyboard tray) are modelled in the
// closed pose in case coordinates, so swinging either for working or service
// inspection is a single rotation about its hinge axis. `scr_a` lets a service
// swing be dialled in - try -D scr_a=90.
scr_a = scr_tilt_use;

module screen_pose() {
    translate([0, scr_hinge_y, scr_hinge_z])
        rotate([scr_a, 0, 0])
        translate([0, -scr_hinge_y, -scr_hinge_z])
            screen_whole();
}

// Keyboard tray in the open pose (single rotation about its hinge).
module kbd_pose() {
    translate([0, kbd_hinge_y, kbd_hinge_z])
        rotate([-kbd_open_deg, 0, 0])
        translate([0, -kbd_hinge_y, -kbd_hinge_z])
            kbd_tray();
}

module kickstand_deployed(sx) {
    translate([sx*ks_track_x, ks_pivot_y, ks_pivot_z])
        rotate([ks_deploy_deg, 0, 0]) kickstand_local();
}

module assembly() {
    color("Gainsboro")             body_whole();
    color("DarkSlateGray")         divider();
    color("Silver")                cover("left");
    color("Silver")                cover("right");
    color("Tomato")                pwr_cap_local();
    color("DarkOrange")            pwr_retainer_local();
    color("SteelBlue",  0.80)      screen_pose();
    color("DimGray",    0.80)      kbd_pose();
    for (sx = [-1, 1]) color("DarkGray") kickstand_deployed(sx);
    %translate([-170, -110, -1.2]) cube([340, 330, 1.2]);   // desk
}

// ---------------------------------------------------------------------------

module print_xz() { scale(apply_shrink ? [shrink_scale, 1, shrink_scale] : [1, 1, 1]) children(); }
module print_xy() { scale(apply_shrink ? [shrink_scale, shrink_scale, 1] : [1, 1, 1]) children(); }

if      (part == "divider")     print_xz() divider();
else if (part == "kickstand")    print_xy() kickstand();
else if (part == "pwr_cap")      print_xy() pwr_cap();
else if (part == "pwr_retainer") print_xy() pwr_retainer();
else if (part == "cover_left")   print_xz() cover("left");
else if (part == "cover_right") print_xz() cover("right");
else if (part == "assembly")    assembly();
else if (part == "whole")       body_whole();
else                            print_xz() intersection() { body_whole(); half_keep(part); }

echo(str("Body v2 [", part, "]: ", shell_w, " x ", body_t, " x ", body_h,
         " mm, ledge out to ", ledge_y1));
echo(str("  board z ", mb_z0, "..", mb_z1, " on ", mb_boss_h,
         " mm standoffs; intake plenum ", plenum_t,
         ", exhaust plenum ", plenum_top_h));
echo(str("  chambers: board +/-", board_cav_x, ", pack +/-", pack_cav_x,
         ", cover +/-", cover_x));
echo(str("  display: vertical land y ", scr_land_y_l, "/", scr_land_y_r,
         " (L/R), 4 bores x +/-", hinge_row_x0, "..+/-", hinge_row_x1,
         " at z ", scr_land_z));
echo(str("  keyboard: hinge spans x +/-", kbd_hinge_x_out - kbd_hinge_span_axis,
         "..+/-", kbd_hinge_x_out, ", leaf centre ", kbd_leaf_from_end,
         " from the end -> bores at x +/-", kbd_leaf_cx));
echo(str("    leaf recess y ", kbd_recess_y, " z ", kbd_recess_z, ", ",
         kbd_hinge_leaf[1], " wide; M3 bores y ", kbd_bore_y,
         " clear=", kbd_pad_clear));
echo(str("  spine bar y ", spine_bot_y, " z ", spine_bot_z, ", ",
         spine_span/2, " mm into each half"));
echo(str("  top dowels Ø", body_dowel_d, "x", body_dowel_span,
         " @ yz ", body_dowel_yz, ", pad x ", div_pad_mid_x));
echo(str("  halves are named AS THE MACHINE FACES YOU: left = case +x,",
         " carries the keyboard cable channel; right = case -x, carries",
         " the M.2 pocket and stepped expansion bays"));
