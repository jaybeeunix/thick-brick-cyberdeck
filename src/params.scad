// ===========================================================================
// Cyberdeck VERTICAL case - master parameter file
//
// Every dimension used by the model lives here. Nothing downstream should
// contain a bare number that describes a real-world part.
//
// Each value is tagged with its provenance:
//   [FW]      from Framework's official CAD/drawings (CC BY 4.0), trustworthy
//   [SPEC]    manufacturer published spec, trustworthy but verify by hand
//   [MEASURE] placeholder - MUST be replaced with caliper measurements
//   [GUESS]   my estimate, load-bearing on nothing yet, revisit
//
// ---------------------------------------------------------------------------
// ARCHITECTURE (v2 - vertical)
//
// The machine is no longer a clamshell. The mainboard and battery are stacked
// face to face and stood on edge, forming a flat slab BODY that stands on a
// desk. The display hinges off the TOP of that slab and flips up; the keyboard
// hinges off the BOTTOM and folds down flat onto the desk. Closed, both fold
// forward onto the body's front face and the keycaps face the display.
//
// Coordinate system for the body:
//   X  across the case, centred. Matches Framework's mainboard X exactly, so
//      their boss coordinates transfer untranslated.
//   Y  0 at the REAR outer face, increasing FORWARD (toward the user).
//   Z  0 at the desk, increasing UP.
//
// The mainboard is rotated so its rear edge (hinge/exhaust edge in a laptop)
// points UP and its underside (intake face in a laptop) points REARWARD.
// Framework's board y therefore maps to case z, and board thickness maps to
// case y. Consequences, all of them deliberate:
//   - the laptop's bottom intake becomes a REAR intake, breathing the open
//     air behind the machine instead of a desk surface;
//   - the laptop's rear exhaust becomes a TOP exhaust, which is where hot air
//     wants to go anyway;
//   - the expansion bays, which sit near the board's rear edge, end up near
//     the TOP of the left and right faces - a short cable run to the display
//     hinge, and a long one to the keyboard.
// ===========================================================================

// ---------------------------------------------------------------------------
// Print process
// ---------------------------------------------------------------------------
nozzle_d        = 0.4;   // Snapmaker U1 stock, stainless. See shrink/abrasion notes below.
layer_h         = 0.2;
wall_t          = 2.4;   // 6 perimeters at 0.4 - structural, not decorative
floor_t         = 2.0;
bed             = [270, 270, 270];  // Snapmaker U1. DRIVES PART SPLITTING.

// --- Shrinkage compensation ---------------------------------------------
// The single most important parameter when moving from a PETG prototype to an
// engineering-plastic final. Over a 310 mm part, ABS at 0.7% shrinks 2.2 mm -
// far more than any clearance in this file. The prototype and the final part
// are NOT the same object unless this is applied.
//
// Applied as a global XY scale of 1/(1-shrink) at the top level. Holes scale
// with it, which is approximately correct since they shrink too.
//   PETG 0.002 | ABS 0.007 | ASA 0.006 | PC 0.007 | PA-CF 0.003
shrink_xy       = 0.002;              // currently: PETG
shrink_scale    = 1/(1-shrink_xy);
apply_shrink    = true;               // applied to printable exports only

// Clearances. FDM prints come out slightly oversized on inside features;
// these are the gaps designed in around each fixed part.
clr_slip        = 0.40;  // part drops in by hand, can be removed
clr_snug        = 0.10;  // light press (calibrated from coupon_hinge row C; A 0.30 & B 0.20 loose)
clr_hinge       = 0.10;  // metal hardware seating into printed pockets

// ---------------------------------------------------------------------------
// Framework Laptop 13 Mainboard
// Framework's own coordinate system, kept verbatim:
//   x: -113.45 .. +113.45  (centred)
//   y:  -27.00 .. + 77.83  (0 is NOT the edge)
// Source: Framework-Laptop-13/Mainboard/OpenSCAD/tray.scad
//
// In this case the board stands on edge: Framework's +y (rear edge, exhaust
// and display connector) points UP, and the board's underside faces REARWARD.
// ---------------------------------------------------------------------------
mb_size         = [226.90, 104.83];      // [FW] PCB outline, becomes width x HEIGHT
mb_y_min        = -27.00;                // [FW]
mb_y_max        =  77.83;                // [FW]

// --- Component heights ----------------------------------------------------
// [FW-DXF] sheet 3, "Limit Area". These replace a 12.0 mm guess that was out
// by nearly 3x and was setting the body's depth directly.
//
// The sheet gives per-zone keep-out heights for each face of the board, plus
// a block of fan notes. Read off the vectors, not the raster:
//
//   TOP of PCB     H = 3.0 over the main area, 2.4 along a strip at the
//                  bottom, 0 at the edges
//   BOTTOM of PCB  H = 1.0
//   FAN            4.2 above the PCB top, 1.1 below the PCB bottom, with
//                  0.45 of air gap above the spindle and 0.6 below.
//                  Total fan height 5.4 - it sits in a cut-out in the board.
//
// So the fan, not the general component field, sets the clearance on both
// faces, and it needs 4.65 forward and 1.70 rearward.
// pcb_t is CALIPER-MEASURED at a bare spot on the board - the drawing
// dimensions the components either side and never the board itself, so this
// was the last estimate left in the depth stack. 1.1 is a normal thickness
// for a laptop mainboard; the 1.6 previously assumed is the desktop default
// and was wrong by half a millimetre of body depth.
//
// Watch out: pcb_t and fan_h_bot are both 1.1 for entirely unrelated reasons.
// That coincidence looks like a copy-paste error and is not one.
pcb_t           = 1.1;                   // [MEASURE] bare PCB, calipers
mb_h_top        = 3.0;                   // [FW-DXF] general keep-out, top face
mb_h_bot        = 1.0;                   // [FW-DXF] general keep-out, bottom face
fan_h_top       = 4.2;                   // [FW-DXF] fan proud of the PCB top
fan_h_bot       = 1.1;                   // [FW-DXF] fan proud of the PCB bottom
fan_gap_top     = 0.45;                  // [FW-DXF] air gap over the spindle
fan_gap_bot     = 0.6;                   // [FW-DXF] air gap under the fan
fan_h           = 5.4;                   // [FW-DXF] fan overall

mb_clear_top    = max(mb_h_top, fan_h_top + fan_gap_top);   // 4.65
mb_clear_bot    = max(mb_h_bot, fan_h_bot + fan_gap_bot);   // 1.70
mb_thick        = pcb_t + mb_clear_top;  // 5.75, PCB rear face to front of parts
mb_keepout_bot  = mb_clear_bot;          // 1.70

// Consistency check on the fan numbers. The fan sits in a CUT-OUT in the
// board rather than on top of it, so its overall height should be its two
// protrusions added - not its protrusions plus the board. 4.2 + 1.1 = 5.3
// against a stated 5.4, so the cut-out reading holds to 0.1 mm, and it holds
// independently of pcb_t. If instead the board thickness belonged in that
// sum, the measurement above would have broken the check.
fan_h_sum       = fan_h_top + fan_h_bot;
fan_in_cutout   = abs(fan_h_sum - fan_h) < 0.2;

// --- Fan, exhaust and expansion bays --------------------------------------
// All [FW-DXF], extracted with tools/dxf_views.py and tools/dxf_circles.py
// against a datum fixed by the four D4.4 mounting holes - which land on
// tray.scad's coordinates exactly, and are confirmed by a D0.2 origin marker
// the drawing carries at (0, 0).
//
// The fan's R33 envelope appears on sheet 2 as a D66 circle and on sheet 4 as
// an R33 arc, both centred on (-56.500, 33.330). Two independently drawn
// sheets agreeing to three decimals is the same cross-check that validated
// the hinge bolt pattern.
fan_centre      = [-56.50, 33.33];
fan_r           = 33.0;

// Exhaust. Three outlets in a face that stands 6.70 mm PROUD of the PCB's
// rear edge (77.83 -> 84.53, with the inner outlet lip at 81.40), each 19.2
// wide with 3.6 mm ribs between them, spanning 64.8 mm in total - matching
// sheet 4's 6.7 protrusion and "UMA fan size: 64.8 x 18.06 x 6.54, pitch 1.2 mm".
//
// It blows along +y, which in this case is straight UP. The whole vertical
// architecture was argued for on the guess that it would; it does.
exh_face_y      = 84.53;                 // [FW-DXF] sheet 4 max shroud edge (77.83 + 6.70)
exh_x           = [-89.00, -24.20];
exh_slot_n      = 3;
exh_slot_w      = 19.20;
exh_rib         = 3.60;

// Four USB-C expansion-card connectors, two per side, sitting on the board's
// left and right edges. Position from the connectors' corner pegs; the body
// spans 12.84 mm along the board's y.
bay_y           = [15.95, 56.55];        // centres, board coords
bay_span        = 12.84;                 // connector body along y
bay_x           = mb_size[0]/2;          // they sit on the board edge

// --- Framework Expansion Card ---------------------------------------------
// github.com/frameworkcomputer/ExpansionCards, Mechanical/OpenSCAD and
// Mechanical/Retrofit/2D. Card body from the released OpenSCAD model, which
// bounds at exactly 30.00 x 32.00 x 6.80; the retrofit PCB drawing confirms
// the internals and gives the port window the card itself presents.
card_size       = [30.0, 32.0, 6.8];     // [FW] width, insertion length, thickness
card_pcb        = [26.0, 30.0, 0.8];     // [FW] the card's own PCB
card_wall       = 1.5;                   // [FW] card shell
card_port_win   = [16.80, 5.46];         // [FW] "Enclosure opening" on the card

// In case axes: the card's width runs up Z, its thickness through Y, and it
// inserts along X through the side rail.
bay_open_z      = card_size[0];          // 30.00
bay_open_y      = card_size[2];          //  6.80
bay_depth       = card_size[1];          // 32.00
bay_opening_known = true;

// Vertical alignment and insertion depth from the Framework reference files:
//   usbc_rec_ch   LOTES AUSB0534-P203A61 CH0.50: plug CL sits 0.50 above PCB top
//   card_plug_y   ExpansionCard.scad: usb_c_h (2.2) + usb_c_r (1.315) = 3.515 above card floor
//   bay_plug_neck Printable Case bottom_cover_r_full.stl: inner card face sits at
//                 |x| = 115.92 (2.47 mm outboard of mb_size[0]/2 = 113.45 for the exposed plug neck)
usbc_rec_ch     = 0.50;                  // [FW-CONN] plug CL above PCB top face
card_plug_y     = 3.515;                 // [FW] plug CL above card bottom face
bay_plug_neck   = 2.47;                  // [FW-STL] exposed USB-C plug neck (115.92 - 113.45)
card_rail_h     = 4.25;                  // [FW] ExpansionCard.scad rail groove ceiling above card floor
card_rail_depth = 0.81;                  // [FW] ExpansionCard.scad rail groove depth per side
card_rail_end   = card_wall;             // [FW] 1.50 mm solid bezel at outer end (groove stops here)

// ...and here is the problem the dimensions bring with them.
//
// A card has to span from the board's edge, where it plugs in, out to the
// case's outer face, where its port has to be reachable. Even with the
// 2.47 mm plug neck putting the card's outer face at |x| = 147.92, that
// still ends 8.48 mm short of the 156.40 mm outer wall (42.95 mm total
// from PCB edge to outer face).
//
// The cause is structural, not an oversight: the case is 312.8 wide because
// the DISPLAY is 308, while the board it has to reach is 226.9. A Framework
// 13 is about 296.6 wide, which leaves ~2.9 mm of wall past a seated card -
// so this case is ~8.1 mm per side wider than the cards were designed for.
//
// Nothing in the width budget can absorb that: narrowing the side rails
// below hinge_base_w breaks the hinge mounts, and moving the board off-centre
// breaks one rail for the sake of the other. On the right side, the model
// solves this with stepped pockets (card guide inboard, flared plug well
// outboard); see the README for details and left vs right tradeoffs.
// (bay_card_x0 / bay_card_x1 / bay_recess are derived below, once shell_w exists.)

// Five M2.5 fastener bosses. [FW] Four are tray.scad's, confirmed against the
// DXF to three decimals. The fifth is tray.scad's only derived coordinate -
// written as (26.2+30.8)/2 and mb_y_min+4.6/2 rather than measured - and the
// DXF puts it at (28.500, -24.650) at D4.6, so the reconstruction was right
// to 0.05 mm. Use the measured value.
mb_bosses = [[   28.500, -24.650],
             [-111.15,  67.05],
             [-111.15,   3.05],
             [ 110.50,  71.85],
             [ 111.00,   4.15]];
mb_boss_od      = 6.0;                   // [FW] boss outer diameter
mb_boss_id      = 4.4;                   // [FW] the PCB's mounting hole

// Framework's own tray reads the boss as: a 6.0 pillar, then a 1.0-tall 4.3
// spigot that enters the PCB hole and locates the board, with a bore up the
// middle for the fastener. Copied rather than reinvented.
//
// Framework's tray uses 5.0 (1.0 is the bare keepout minimum). We use 8.0, and
// in v2 the reason is purely thermal: this gap is now the INTAKE PLENUM. Air
// enters the rear vents, fills this 8 mm space, and is drawn straight into the
// fan's underside inlet. In v1 the 8 mm existed to make room for a splice
// plate under the board; that structure is gone, and the airflow argument is
// the one that survives.
mb_boss_h       = 8.0;
mb_boss_spigot_d = mb_boss_id - 0.2;     // [FW] 4.3, slip fit into the PCB
mb_boss_spigot_h = 1.0;                  // [FW]
mb_insert_bore  = 3.5;                   // [FW] tray.scad insert bore, M2.5

// M.2 2230 WiFi card mount [FW].
//
// Note x = 138.65 is OUTSIDE the 226.9-wide PCB (which ends at 113.45). That
// is not an error in the transcription: Framework's own tray reaches a tongue
// out past the board edge to reach this boss, because the card hangs off the
// board's right-hand side. In v1 that was free - the card sat in 40 mm of
// empty side margin. In v2 that margin is the solid right-hand side rail, so
// the card needs a pocket cut through it. Flagged rather than assumed.
wifi_boss       = [138.65, -15.08, 1.49];
wifi_card       = [22.0, 30.0];          // [SPEC] M.2 2230, w x l
wifi_overhang   = wifi_boss[0] - mb_size[0]/2;   // 25.20 mm clear of the PCB
wifi_boss_od    = 6.0;                   // [FW] tray.scad flat-topped M2 boss (no spigot)
wifi_boss_h     = mb_boss_h + pcb_t + wifi_boss[2];  // 10.59 above rear wall inner face
wifi_boss_bore  = 1.8;                   // M2 screw pilot in printed plastic
wifi_boss_bore_d = 4.0;

// 10-pin battery connector on mainboard (Hefeng AWB11-S10F1A-HF), sheet 1 DXF.
mb_bat_conn_x   = [-102.95, -79.25];     // [FW-DXF] board coords
mb_bat_conn_y   = [-26.00,  -17.80];     // [FW-DXF] board coords

// Onboard momentary tact power switch (Dawning TST71A-N-220-S017, 2.0x3.0x0.6 mm,
// Ø0.85 actuator), [FW-DXF] sheets 1 & 4 (8.55 left, 2.34 above top-right M2.5 boss).
mb_pwr_sw       = [101.95, 74.19];       // [FW-DXF] board coords

// ---------------------------------------------------------------------------
// Framework Laptop 13 Battery (55Wh, FWKNAQ9)
// Source: Framework-Laptop-13/Battery/fw_13_5inch_battery.pdf
// NOTE: design to the swollen thickness, not the nominal. Lithium pouch cells
// grow with age and a case machined to nominal will crush an aged pack.
//
// v2: the pack is FOLDED OVER THE BOARD rather than laid beside it. It sits in
// its own chamber in front of the board's component face, separated by a solid
// divider. That halves the plan footprint and costs ~9 mm of body depth.
// ---------------------------------------------------------------------------
bat_size        = [240.0, 83.0, 6.25];   // [FW] 240 MAX x 83 MAX x 6.25 MAX-after-1k-cycles
bat_swell_extra = 1.0;                   // extra headroom on top of the 6.25 max
bat_t_swollen   = bat_size[2] + bat_swell_extra;
bat_ear_protrude = 12.1;                 // [FW-DXF] centre mounting ear past 83 MAX edge
bat_ear_cx      = -5.0;                  // [FW-DXF] case x when book-folded over board
bat_tab_cx       = [-86.0, -25.0, 25.0, 86.0]; // [FW-STEP/DXF] 4 top retention tab centres, symmetric about x=0
bat_tab_w        = 15.0;                       // [FW-STEP/DXF] nominal tab width
bat_tab_root_r   = 1.5;                        // [FW-STEP/DXF] 8XR1.5 root fillets -> 18.0 mm wide at body edge
bat_tab_protrude = 5.5;                        // [FW-STEP/DXF] protrusion past 83 MAX edge (Z 216.75 -> 222.25)

// The pack must never be loaded by, or touch, the board's components. A solid
// plate stands between them. It is a separate printed part, bolted to integral
// stop pads in the board chamber so it loads from the front after the mainboard
// is installed.
bat_divider_t   = 2.0;

// Where the pack sits over the board, measured from the board's BOTTOM edge.
// Set to 4.5 to lower the pack 3.5 mm for extra battery cable slack while
// keeping 1.21 mm clearance under the bottom-centre mounting ear (12.1 mm past
// 83 MAX edge) inside pack_cav, leaving 17.33 mm uncovered at the top.
bat_over_mb_z   = 4.5;

// ---------------------------------------------------------------------------
// Framework Laptop 13 Hinges (L + R, AM3BA000100)
// Source: Framework-Laptop-13/Hinges/13_5_hinge_*_assy_00.pdf sheet 2
// ---------------------------------------------------------------------------
// Bolt pattern extracted from the DXF vectors (tools/dxf_circles.py), NOT read
// off the PDF. An earlier reading of "3 holes at 18.55 pitch" off the raster
// was wrong: those 18.55 dimensions run along the hinge axis and have nothing
// to do with the bolt pattern.
//
// The bracket view measures 22.80 x 23.35 mm, agreeing with the drawing's
// 22.85 +/-0.10, and carries one row of four features:
//
//      x:   0.000    5.500   14.000   19.500     (mm from the first hole)
//      D:    2.60     2.70     2.70     2.60
//                              ^ SLOT, 0.4 mm of travel
//
// Symmetric at 5.5 / 8.5 / 5.5 rather than evenly pitched. The third feature
// is a slot, not a hole: the DXF has two Ø2.70 arcs 0.4 mm apart sharing
// tangent lines, which is how a slotted hole is drawn. It exists to absorb
// tolerance, so the printed mount should not pin it.
//
// CROSS-CHECKED: the right-hand hinge DXF mirrors this exactly - same 19.500
// span, same 22.80 x 23.35 view, pitches reversed. Two independent drawings
// agreeing is strong evidence the extraction is correct.
//
// CONFIRMED against STEP files, physical 4.0 kg hinge kit, and printed
// coupon: BASE_BRK stands vertically near the front face with the 4-feature
// row running along X (18.55 mm below the pivot axis), and coupon row C
// (0.10 mm undersize) sets clr_snug = 0.10.
hinge_base_holes   = 4;
hinge_base_xs      = [0.000, 5.500, 14.000, 19.500];   // [FW-DXF]
hinge_base_ds      = [2.60,  2.70,  2.70,   2.60  ];   // [FW-DXF]
hinge_base_slot    = [false, false, true,   false ];   // feature 3 is a slot
hinge_base_slot_l  = 0.40;     // slot travel
hinge_base_span    = 19.500;
hinge_hole_d       = 2.70;     // largest of the four - size pockets to this
hinge_base_w       = 22.85;    // [FW] drawing overall height, NOT bracket width (see hinge_base_w_real)
// [FW-STP] Corrected after fixing 0.E0 parsing in tools/stp_cylinders.py.
// Verified against both 13_5_hinge_l_assy.stp, 13_5_hinge_R_assy.stp and the PDFs:
//   BASE_BRK is a 1.0 mm flat plate in XZ (screw axis along Y, normal to body front).
//   Bolt row sits 18.55 mm IN-PLANE (-Z) from the pivot axis (matches 18.55 on drawing).
//   Flange extends 2.80 mm below the bolt row and 2.90 mm above it; 24.80 mm wide in X
//   (2.70 outboard of hole 0, 2.60 inboard of hole 3). Narrow rivet arm is 6.00 mm wide
//   along the outboard edge. Full hinge including inboard barrel spans 45.80 mm in X.
//   CONFIRMED: on the physical 4.0 kg kit both L and R share the 2.20 mm pivot-to-flange Y
//   offset (matching R's joggled inset; 13_5_hinge_l_assy.stp 3.3 kg had 1.30); the rivet-arm pocket clears 4.50 mm on both sides.
hinge_axis_inplane  = 18.55;   // [FW-STP/PDF] pivot to bolt row, in-plane along -Z
hinge_flange_below  = 2.80;    // [FW-STP] bolt row to bottom edge (25.60 - 22.80)
hinge_flange_above  = 2.90;    // [FW-STP] bolt row to top of wide flange (22.80 - 19.90)
hinge_flange_t      = 1.00;    // [FW-STP] BASE_BRK plate thickness
hinge_flange_out    = 2.70;    // [FW-STP] outboard edge to hole 0 (142.20 - 139.50)
hinge_flange_in     = 2.60;    // [FW-STP] hole 3 to inboard edge (120.00 - 117.40)
hinge_base_w_real   = hinge_base_span + hinge_flange_out + hinge_flange_in; // 24.80
hinge_arm_w         = 6.00;    // [FW-STP] narrow rivet arm width along outboard edge
hinge_total_span_x  = 45.80;   // [FW-STP/PDF] full width incl. inboard knuckle barrel
hinge_axis_to_face_l = 2.20;   // [PHYSICAL] matched to R inset (13_5_hinge_l_assy.stp 3.3 kg was 1.30)
hinge_axis_to_face_r = 2.20;   // [FW-STP] confirmed 0.90 mm joggle on physical R hinge
hinge_arm_depth     = 4.50;    // [FW-STP] clears both L (2.90) and R (4.20) rivet arms
hinge_sweep_back    = 8.30;    // [FW-STP] clears full 0..165.8 deg barrel sweep (max 7.73)
hinge_axis_offset  = 1.18;     // [FW] axis centre to reference hole
hinge_envelope_t   = 14.15;    // [FW] max thickness through the knuckle
hinge_open_max     = 165.8;    // [FW] mechanical stop, degrees - SEE BELOW
// Framework sells three torque ratings, all mechanically interchangeable.
// Holding capacity scales directly with this, so it is the cheapest lever
// available if the screen turns out too heavy - no model change required.
//   3.3 = original   3.5 = 2nd gen   4.0 = heavy kit
hinge_kit          = 4.0;      // kg-f/cm - confirmed, heavy kit
hinge_torque_open  = hinge_kit;
hinge_torque_close = hinge_kit + 1.0;    // [FW] close runs ~1.0 above open

// Hinge screws pull directly against printed plastic and will strip.
// Heat-set inserts are not optional here - see README.
hinge_insert_od    = 3.6;      // [GUESS] M2.5 heat-set insert, verify yours
hinge_insert_len   = 5.0;      // [GUESS]

// ---------------------------------------------------------------------------
// Keyboard hinge: TAODAN 360-degree friction torque hinge, in hand
//
// A separate part from the display's, and deliberately so. The keyboard leaf
// needs two thirds of the display's moment and never has to hold a position -
// it rests on the desk when open and on the panel when shut - so a second
// Framework kit was always overkill. More to the point, the Framework
// bracket's 22.80 pivot-to-row offset is what put the keyboard pivot 8.85 mm
// BELOW the desk; a plain butt-form torque hinge, with its leaves in the
// plane of the knuckle, should let the ledge-top pad work as drawn.
//
// "Should" is doing work in that sentence. The listing gives torque and
// nothing else, so every dimension below is a placeholder and the pad cannot
// be cut until they are measured off the part.
// ---------------------------------------------------------------------------
kbd_hinge_Nm       = 0.30;     // [SPEC] per hinge, 1 left + 1 right
kbd_hinge_360      = true;     // [SPEC] ample for the 95 deg swing
kbd_hinge_leaf     = [24.0, 6.45, 1.5];   // [MEASURE] from the axis: length,
                                          // width along the axis, thickness
kbd_leaf_gap       = 0.1;      // [MEASURE] between the two leaves
kbd_leaf_closed_gap = 4.15;    // [MEASURE] gap between facing leaf surfaces when closed parallel
kbd_leaf_axis_off   = kbd_leaf_closed_gap/2;                 // 2.075 axis to each leaf's facing surface
kbd_leaf_seat_off   = kbd_leaf_axis_off + kbd_hinge_leaf[2]; // 3.575 axis to each leaf's seating face (recess depth)
kbd_hinge_knuckle_d = 7.6;     // [MEASURE] knuckle OD - half the Framework's
kbd_hinge_screw    = 3.0;      // [MEASURE] M3
kbd_hinge_insert_od = 4.2;     // M3 heat-set insert
kbd_hinge_insert_len = 5.0;
// Holes are given 4 and 14 from the EXTERNAL leaf edge, and the leaf is 24
// from the axis, so from the axis they are at 20 and 10, pitch 10. Two holes
// strung out along the leaf's length means the bolt line runs PERPENDICULAR
// to the axis - the opposite of the Framework bracket, and the reason this
// hinge needs its own mount rather than a re-cut of that one.
kbd_hinge_hole_r   = [10.0, 20.0];        // from the axis
kbd_hinge_holes    = len(kbd_hinge_hole_r);

// The hinge is 18 mm ALONG the axis: two 7 mm leaves side by side with a gap
// and a little side space. Side by side is what lets them pass each other
// through 360 degrees, and it means the two leaves do NOT share a centreline
// - each is offset along the axis, so the base leaf's holes sit off the
// hinge's centre and the bores have to follow.
//
// The measurements close exactly, which is the useful part:
//
//      2.5 + 6.45 + 0.1 + 6.45 + 2.5 = 18.00
//
// Four numbers taken separately summing to the fifth to 0.00 is a strong
// check that none of them is wrong - the same reasoning that validated the
// hinge bolt pattern against two independently drawn sheets. An earlier pass
// had the leaves at 7.0 and the set overshot 18 by a millimetre; that gap is
// now accounted for.
//
// Bores are still referenced from the hinge's END rather than its centre,
// because that is what the 2.5 was measured from and it keeps the bore
// position independent of the overall:
//
//      leaf near edge   2.5 from the end
//      leaf centre      2.5 + 6.45/2 = 5.725 from the end
kbd_hinge_span_axis = 18.0;    // [MEASURE] overall, along the axis
kbd_leaf_near_edge  = 2.5;     // [MEASURE] hinge end to the leaf's near edge
kbd_leaf_from_end   = kbd_leaf_near_edge + kbd_hinge_leaf[1]/2;   // 5.725
kbd_hinge_closes    = abs(2*kbd_leaf_near_edge + 2*kbd_hinge_leaf[1]
                          + kbd_leaf_gap - kbd_hinge_span_axis) < 0.05;
// Outboard end of each hinge. Chosen, not measured: it puts the 18 mm body
// at x 132..150, inside the rail and clear of everything in the ledge.
kbd_hinge_x_out     = 150.0;
// Which end the base leaf is nearest is still a guess - but a free one. The
// hinges are a mirrored L/R pair, so swapping which goes on which side flips
// it at both stations at once and the mount stays symmetric either way.
kbd_leaf_from_outboard = true;
kbd_hinge_known    = true;

// ---------------------------------------------------------------------------
// Keychron K3 V2 (75%, low profile)
// Source: Keychron published spec. In v2 the keyboard is no longer dropped
// into a pocket in the base - it is carried in its own hinged tray that folds
// down onto the desk, so it needs a frame around it, not a recess under it.
// ---------------------------------------------------------------------------
// All four figures are caliper-measured and supersede Keychron's published
// spec. Note kbd_h_front measures to the top of the NEAREST KEYCAP, not to the
// front edge of the case - which is why it reads taller than Keychron's 17 mm
// rather than shorter. Different datum, not a contradiction. The usable rake
// across the keyboard is 2.75 mm, not the 5 mm the spec implies.
// THE BOTTOM CASE IS REMOVED. That drops the keyboard 2 mm and exposes its
// mounting holes, which is what finally answers how it is retained - the
// tray screws to it rather than gripping it. The keycaps still stand 9.5
// above the keyboard's own upper surface; it is the underside that goes.
kbd_bottom_case = false;                 // keep the plastic bottom case?
kbd_drop        = kbd_bottom_case ? 0.0 : 2.0;   // [MEASURE] height removed;
                                                 // the port check implies ~1.86

kbd_size        = [306.25, 116.5];       // [MEASURE]

// THE TALLEST POINT, not the back row, is what the pocket has to clear -
// and re-measuring with the bottom case off put it at 20.7, toward the FRONT
// of the last row rather than at the back. The original 21.5 / 18.75 pair
// was read as back-tall / front-short; the re-measure says that is the wrong
// way round, so the rake's SIGN is now in question and nothing structural
// should lean on it.
kbd_h_max       = 20.7;                  // [MEASURE] tallest point, case off
kbd_cap_proud   = 9.5;                   // [GUESS] keycap above the case top
kbd_recess      = kbd_h_max - kbd_cap_proud;     // 11.2, palm rest height

// Kept for the rake estimate only. Superseded by kbd_h_max for anything that
// sets geometry, and the direction needs confirming: measure the keycap tops
// at both ends with the case off.
kbd_h_rear      = 21.5 - kbd_drop;       // [MEASURE, SUSPECT] back row
kbd_h_front     = 18.75 - kbd_drop;      // [MEASURE, SUSPECT] front row
kbd_rake        = kbd_h_rear - kbd_h_front;
kbd_rake_known  = false;

// Factory screws: KA2.0 x 6.0, head D3.5 - a 2 mm self-tapper. Pilot in
// plastic is 1.7, clearance 2.5, both of which turn up in the CAD.
kbd_screw_d     = 2.0;                   // [MEASURE] KA2.0
kbd_screw_len   = 6.0;                   // [MEASURE]
kbd_screw_head  = 3.5;                   // [MEASURE]
kbd_screw_pilot = 1.7;
kbd_screw_clear = 2.5;
// --- Mount pattern -------------------------------------------------------
// [FW-DXF] from Keychron's aluminium-plate drawing, converted from DWG with
// dwg2dxf and read with tools/dxf_circles.py. Ten D1.70 holes - exactly a
// KA2.0 self-tap pilot.
//
// Established by cross-check rather than by trusting one file: every one of
// the plate's D1.70 x coordinates also appears in the bottom case's D1.70
// set at the same absolute value, so the two sources share an origin and the
// holes are a real shared feature. The top case's 16 x D3.00 set, which
// looked promising earlier, matched the bottom case at only 1 of 16 and is
// something else.
//
// The depth axis needed one inference: the plate drawing's y runs opposite
// to the STEP files' z, so from_rear = 10.5 - plate_y. It checks out on its
// own: the two holes nearest the rear edge land at x 115.0 and 191.0, which
// is -38.12 and +37.88 either side of the keyboard's centreline - a
// symmetric pair 6 mm in from the back, exactly what flanks a centred USB-C
// port. That both confirms the sign and agrees with the measured port.
//
// Offsets from the keyboard's REAR-LEFT corner.
// [from the left edge, from the rear edge, POST HEIGHT above the desk].
//
// The heights are [MEASURE] and they are not a slope to model: the gradient
// runs 0.117 / 0.041 / 0.033 per mm back to front, so the keyboard's
// underside is stepped rather than one tilted plane. Per-post facts.
//
// They also confirm the extracted pattern a third time. Grouped by distance
// from the rear the posts come out 2 / 4 / 2 / 2, exactly as described back
// to front, and the pair of 10.4s is the pair flanking the centred USB-C.
kbd_mount_xz = [[115.00,  6.00, 10.40], [191.00,  6.00, 10.40],
                [ 20.00, 29.50, 10.25], [ 77.00, 29.50, 10.25],
                [229.00, 29.50, 10.25], [286.00, 29.50, 10.25],
                [ 81.80, 86.50,  7.91], [214.80, 86.50,  7.91],
                [286.00, 96.00,  7.60], [ 25.11, 98.50,  7.60]];
kbd_mount_known = true;
kbd_mount_rear_off = 1.8;                // [MEASURE] shift from pocket rear wall toward user (+z, away from pivot)

// Screws come DOWN through the keyboard - the plate is already countersunk
// for them - so the tray provides POSTS for them to thread into, the way the
// removed bottom case's bosses did. Not clearance holes and counterbores,
// which is what an earlier pass had: that assumed the screws ran up from
// underneath, and it would have left nothing for them to bite.
//
// The posts also mean the keyboard stands OFF the floor rather than resting
// on it, which is what you want with the bottom case gone - the PCB's solder
// side and whatever hangs below it get clearance instead of bearing on
// plastic.
//
// Post heights are per-post and live in kbd_mount_xz. They do NOT add to the
// tray's thickness: 20.7 and 4.65 are both referenced to the desk - the
// surface the keyboard rests on, which is the tray floor - so the standoff
// is already inside them. An earlier pass added kbd_post_h on top of both
// and inflated the package by 3 mm for nothing.
kbd_post_od      = 4.1;                          // [MEASURE] post outer diameter (-0.7 mm total fit trim from 4.8)
kbd_post_pilot   = kbd_screw_pilot;              // 1.70, KA2.0 self-tap
kbd_post_bore_z  = 5.0;                          // pilot depth from each top
kbd_kb_stack     = 3.0;                          // [GUESS] plate + PCB
kbd_post_grip    = kbd_screw_len - kbd_kb_stack;
kbd_post_min_h   = min([for (p = kbd_mount_xz) p[2]]);
kbd_post_ok      = kbd_post_bore_z >= kbd_post_grip
                   && kbd_post_bore_z <= kbd_post_min_h + wall_t - 0.8;
kbd_mass        = 0.396;                 // [SPEC] kg, K3 V2 bare

// ---------------------------------------------------------------------------
// Zhaocailin 12.3" 1920x720 touchscreen
// Active area derived from diagonal + 8:3 aspect. Everything else is a
// placeholder until the panel is in hand.
//   w = 12.3 * 8/sqrt(8^2+3^2) = 292.5 mm
//   h = 12.3 * 3/sqrt(8^2+3^2) = 109.7 mm
//
// CONNECTION: single USB-C carrying power, DP alt-mode video, and touch.
// User-verified working. This removes the HDMI driver-board compartment and
// the eDP adapter entirely - the screen needs one USB-C cable through the hinge
// into an expansion bay, and nothing else. The bay it plugs into is now near
// the TOP of the body, a few centimetres from the hinge.
// ---------------------------------------------------------------------------
lcd_module      = [308.0, 132.0, 12.15]; // [MEASURE] panel slab, thinnest section
lcd_corner_r    = 4.5;                   // [MEASURE] ~4.5 mm corner radius; front glass flush
lcd_usbc_bay    = 1;                     // expansion bays consumed by the display

// Bezels, measured: top / right / bottom / left. Asymmetric - the bottom is
// nearly double the others, which is normal for a panel with its row driver
// along one long edge.
lcd_bez         = [7.0, 7.0, 12.0, 7.0]; // [MEASURE]

// Two independent estimates of the active area:
//   from bezels:    308-7-7 = 294.0 wide, 132-7-12 = 113.0 tall  (aspect 2.602)
//   from 12.3" 8:3: 292.5 wide, 109.7 tall                       (aspect 2.667)
// User powered-on check confirmed the pixels come right up to the measured
// 7 / 7 / 12 / 7 mm bezel lines, so the bezel-implied bounds govern. Keep
// scr_lip conservative so assembly tolerance never covers active pixels.
lcd_active_bez  = [lcd_module[0] - lcd_bez[1] - lcd_bez[3],
                   lcd_module[1] - lcd_bez[0] - lcd_bez[2]];
lcd_active_spec = [292.5, 109.7];        // [SPEC]   derived from diagonal
lcd_active      = [max(lcd_active_bez[0], lcd_active_spec[0]),
                   max(lcd_active_bez[1], lcd_active_spec[1])];  // worst case

// Front lip. Overlaps the bezel to retain the panel, but leaves margin so an
// assembly error cannot put plastic over pixels. 3 mm of margin on a 7 mm
// bezel also absorbs the 3.3 mm disagreement above.
scr_lip_margin  = 3.0;
scr_lip         = [for (b = lcd_bez) min(b - scr_lip_margin, 6.0)];

// Visible aperture in the screen front.
scr_aperture    = [lcd_module[0] - scr_lip[1] - scr_lip[3],
                   lcd_module[1] - scr_lip[0] - scr_lip[2]];

// The active area is not centred in the module: the 12 mm bottom bezel pushes
// it 2.5 mm above centre. In v1 the hinge was on that bottom edge, so the
// thicker rail landed where structure was wanted. In v2 the hinge is on the
// TOP edge, so the thick bezel is now at the FAR end from the hinge - the
// heavier rail is at the free end of the swinging mass, which is the worst
// place for it. See the torque check below.
lcd_active_offset_y = (lcd_bez[2] - lcd_bez[0])/2;

// Raised bump on the rear of the panel, centred in both axes.
lcd_bump        = [130.5, 100.25, 11.34];      // [MEASURE] w x h x extra thickness
lcd_depth_max   = lcd_module[2] + lcd_bump[2]; // 23.49 total through the bump

// Bump position, derived from "centred on the back".
lcd_bump_x0     = (lcd_module[0] - lcd_bump[0])/2;   // 88.75 from left panel edge
lcd_bump_y0     = (lcd_module[1] - lcd_bump[1])/2;   // 15.875 from bottom panel edge

// USB-C exits the LEFT face of the bump, facing -X, so the plug extends
// leftward into the flat region beside the bump.
lcd_usbc_side   = "left";
lcd_usbc_y_bump = 30.8;                  // [MEASURE] connector bottom, up from bump bottom
lcd_usbc_z_back = 5.0;                   // [MEASURE] out from the display's rear face

// Position relative to the panel, which is what the screen model needs.
lcd_usbc_x      = lcd_bump_x0;                     // 88.75 from panel left edge
lcd_usbc_y      = lcd_bump_y0 + lcd_usbc_y_bump;   // 46.675 from panel bottom edge

// Room available for the plug and its turn. The bump does not extend into
// this region, so the full bump depth is free here - it is a large pocket,
// not a tight channel.
usbc_run_x      = lcd_bump_x0;           // 88.75 mm of lateral run to the left wall
usbc_run_y      = lcd_usbc_y;            // 46.675 mm down to the hinge line
usbc_depth      = lcd_bump[2];           // 11.34 mm of depth beside the bump

// A straight plug fits. An earlier note in this file claimed a right-angle
// plug was required because the bump is only 11.34 mm proud; that was wrong -
// the cable turns in the 88.75 x 46.675 mm pocket beside the bump, not within
// the bump's thickness. User plans a straight plug with ~5 mm round cable.
lcd_usbc_plug_type = "straight";
lcd_usbc_cable_od  = 5.0;                // [MEASURE] round cable jacket OD
usbc_plug_body  = [24.0, 12.0, 7.0];     // [GUESS] straight plug + strain relief
usbc_bend_r     = 18.0;                  // [GUESS] min bend radius, thin cable

// Display OSD controls, speaker grilles, and 3.5 mm headphone jack sit on
// the TOP face of the bump; the screen leaves the whole top of the bump open.
lcd_ctrl_face   = "top";

// Rear mounting holes: four M4 bosses on a 75 x 60 rectangle (separate from
// the standalone Raspberry Pi mount, whose removable standoffs are removed so
// that area sits flush with the 11.34 mm bump). Self-consistent with width:
//   130.5 - 2*27.5 = 75.5, matching the stated 75 mm span.
// These holes are the structural attachment for the screen housing - far better
// than clamping the bezel, which would stress the panel glass.
lcd_mnt_span    = [75.0, 60.0];          // [MEASURE] hole rectangle, w x h
lcd_mnt_inset_x = 27.5;                  // from each bump side edge
lcd_mnt_inset_y = 10.96;                 // lower holes, up from bump bottom
lcd_mnt_screw   = 4.0;                   // [MEASURE] M4 (separate from Pi mount)
lcd_mnt_depth   = 5.0;                   // [MEASURE] safe max M4 thread depth into panel

// ===========================================================================
// DERIVED ENVELOPE - recomputed, never hand-entered
// ===========================================================================

// --- Width -----------------------------------------------------------------
// Unchanged in principle from v1: the display (308) is wider than the keyboard
// (306.25) and wider than the board (226.9) and pack (240), so the PANEL sets
// the case width. Everything shares one outer width so the folded stack closes
// flush.
kbd_clr_xy      = clr_slip;
mb_clr_xy       = clr_slip;
body_inner_w_req = max(mb_size[0] + 2*mb_clr_xy, bat_size[0] + 2*clr_slip);
shell_w         = max(body_inner_w_req, lcd_module[0]) + 2*wall_t;   // 312.80
body_outer_w    = shell_w;
scr_outer_w     = shell_w;
body_inner_w    = shell_w - 2*wall_t;
case_corner_r   = 6.0;                   // shared outer corner & front-edge fillet radius

// Folding the pack over the board leaves the board 226.9 wide inside a 308 mm
// cavity - 40.5 mm of clear width down each side. In v1 that width was
// consumed by the keyboard. Here it is spent, to the millimetre, on:
//
//   25.0  SIDE RAIL   solid full-height column carrying both hinge mounts
//    8.0  FLANGE      land the front cover screws into
//    7.5  (slack)     pack clearance and the divider's capture lip
//
// which is what sets rail_w. It is the tightest budget in the design, because
// the pack is 240 wide and the display fixes the case at 308.
side_margin     = (body_inner_w - mb_size[0])/2;
rail_w          = 25.0;                  // >= hinge_base_w_real (24.80)
rail_x          = body_inner_w/2 - rail_w/2;    // centre of each rail
board_cav_x     = body_inner_w/2 - rail_w;      // 129.00
rail_takes_hinge = rail_w >= hinge_base_w_real;
rail_clears_pcb = board_cav_x >= mb_size[0]/2 + mb_clr_xy;

// Can an expansion card actually reach the outer wall? See the long note by
// card_size: with bay_plug_neck=2.47, the outer card face lands at 147.92,
// 8.48 mm short of shell_w/2=156.40.
bay_card_x0     = mb_size[0]/2 + bay_plug_neck;          // 115.92 (inboard card face)
bay_card_x1     = bay_card_x0 + card_size[1];            // 147.92 (outboard card face)
bay_reach       = shell_w/2 - mb_size[0]/2;              // 42.95
bay_recess      = shell_w/2 - bay_card_x1;               //  8.48 (behind outer face)
bay_card_seats  = bay_recess <= 3.0;                     // false - stepped pockets used on right


// --- Body depth (Y), rear to front -----------------------------------------
// rear wall | intake plenum | board+components | divider | pack | cover
y_rear_wall     = wall_t;                            //  2.40
plenum_t        = mb_boss_h;                         //  8.00  INTAKE
y_pcb           = y_rear_wall + plenum_t;            // 10.40  PCB rear face
y_comp          = y_pcb + mb_thick;                  // 22.40  front of components
y_bat0          = y_comp + bat_divider_t;            // 24.40  pack rear face
y_bat1          = y_bat0 + bat_t_swollen;            // 31.65  pack front face
cover_t         = 3.0;                               // front cover panel
body_t          = y_bat1 + clr_slip + cover_t;       // 35.05  body thickness

// --- Screen ----------------------------------------------------------------
scr_bezel_t     = 1.5;                   // front lip retaining the panel
scr_outer_t     = lcd_depth_max + wall_t + scr_bezel_t;   // 27.39
scr_outer_h     = lcd_module[1] + 2*wall_t;               // 136.80 vertical height

// --- Keyboard tray ---------------------------------------------------------
// The tray fully CONTAINS the keyboard - rim level with the tallest keycap,
// not keycaps standing proud of it. Closed, that rim is what faces the panel,
// so the rim is what touches first and the keycaps never reach the glass.
// A soft lip on the rim is wanted; keycaps against glass is how a panel gets
// scuffed over a few hundred open/close cycles.
// Pocket has to hold the standoff as well as the keyboard now.
kbd_tray_t      = wall_t + kbd_h_max;                     // 23.10
kbd_tray_w      = max(shell_w, kbd_size[0] + 2*kbd_clr_xy + 2*wall_t);  // 312.80 (flush with body & screen)

// --- Body height (Z) -------------------------------------------------------
// Set by a chain, bottom up, and every link is forced:
//
//   ledge        the keyboard hinge has to sit at least the tray's own
//                half-thickness off the desk or the tray cannot lie flat.
//                A couple of mm above that is the keyboard's rake.
//   display      hangs on the FRONT of the body, so its bottom edge has to
//                clear the top of that ledge - it cannot overlap it.
//   body         runs from the desk to the top of the hanging display.
//
// The board's own 104.83 fits inside that with room to spare, so unlike the
// width - where the display and the pack fight over every millimetre - the
// height is set entirely by how the leaves fold.
kbd_rake_rise   = 2.0;                               // tray nose-down, in mm
ledge_h         = kbd_tray_t/2 + kbd_rake_rise;      // 13.95
// Lifting the panel above the minimum is the one ergonomic knob in the
// design: it is what buys usable tilt, because the panel's bottom edge has to
// clear the folded-down keyboard before it can swing at all. Costs package
// height one-for-one, and a taller keyboard tray to go on covering it.
// Set to 18: the panel's bottom edge starts 3.5 mm BELOW the top of the
// folded-down keyboard tray at 0, which blocks the swing completely. 15 mm
// lifted it clear; 18 mm raises the screen +3 mm for 6.85 mm spare travel
// clarity. 25 buys nothing more; 35 stops the kickstand stowing.
scr_rise_extra  = 18;
scr_rise        = ledge_h + clr_slip + scr_rise_extra;
body_h          = scr_rise + scr_outer_h;            // 168.75 at extra = 18

mb_clr_z        = clr_slip;
mb_stack_h      = mb_size[1] + 2*mb_clr_z;           // 105.63
rail_min        = 10.0;                              // minimum rail above/below
body_h_min      = mb_stack_h + 2*rail_min;           // 125.63
body_h_ok       = body_h >= body_h_min;

// Board sits centred in the height. Framework's board y maps to case z.
mb_z0           = (body_h - mb_size[1])/2;           // 23.16, PCB bottom edge
mb_z1           = mb_z0 + mb_size[1];                // 120.815, PCB top edge
plenum_top_h    = body_h - wall_t - mb_z1;           // exhaust plenum above the board

// --- Board coordinates -> case coordinates --------------------------------
// Framework's board y maps to case z. Framework's board x maps to case x
// NEGATED, and that minus sign is not a convention - it is forced.
//
// The board frame (x right, y to the laptop's rear, z out of the component
// face) is right-handed. The case frame is too, and in it the board has to
// sit with its component face FORWARD (+y, so the underside breathes out the
// back) and its rear edge UP (+z, so the exhaust blows up). That pins two
// axes, and the third follows from the handedness:
//
//      x_board = y_board x z_board = (+z_case) x (+y_case) = -x_case
//
// Copying the board's x across unchanged, which is what the model did until
// now, is a REFLECTION rather than a rotation: it builds a mirror-image
// machine. Nothing in a bounding box or a manifold check catches that - the
// part is perfectly valid, it is just the wrong hand. What catches it is
// looking at the thing and noticing the WiFi card is on the wrong side.
//
// Everything above this line stays in Framework's coordinates, faithful to
// the drawing. Everything below goes through these two functions.
function mb_cx(x) = -x;
function mb_z(y)  = mb_z0 + (y - mb_y_min);
function mb_cx_range(a, b) = [min(mb_cx(a), mb_cx(b)), max(mb_cx(a), mb_cx(b))];

// --- Which side is "left"? -------------------------------------------------
// One convention, stated once, because getting it wrong in prose is as easy
// as getting the mirror wrong in geometry - and this file managed both.
//
// LEFT and RIGHT always mean AS THE MACHINE FACES YOU. The viewer stands at
// +y looking along -y with +z up, so
//
//      right = direction x up = (0,-1,0) x (0,0,1) = -x
//
//      viewer's LEFT  = +x_case  = -x_board
//      viewer's RIGHT = -x_case  = +x_board
//
// Note this is the opposite of reading the model's x axis as if it pointed
// right, which is the natural mistake and the one to watch for. Consequences
// worth having written down:
//
//      fan and exhaust   board -x  -> case +x  -> the viewer's LEFT
//      M.2 WiFi card     board +x  -> case -x  -> the viewer's RIGHT
//
// which is a happy accident: the two rails each carry one job.
function side_of(x_case) = (x_case > 0) ? "left" : "right";
function side_x(side)    = (side == "left") ? 1 : -1;

fan_cx          = mb_cx(fan_centre[0]);
fan_z           = mb_z(fan_centre[1]);
fan_z_range     = [fan_z - fan_r, fan_z + fan_r];
fan_x_range     = [fan_cx - fan_r, fan_cx + fan_r];
exh_z           = mb_z(exh_face_y);
exh_cx          = mb_cx_range(exh_x[0], exh_x[1]);
bay_z           = [for (y = bay_y) mb_z(y)];

// --- Which bay the display plugs into --------------------------------------
// The upper bay on the LEFT, which is the one nearest the fan exhaust and so
// the one nearest the top of the case, where the display hinge is.
//
// The exhaust is on the left because the fan is (board -x), and the M.2 card
// is on the right (board +x), so this choice also keeps the display's cable
// out of the rail that the WiFi card already occupies. One job per rail.
//
// Thermally it is fine, which is worth checking rather than assuming: the
// bay sits 24.5 mm to the side of the exhaust's nearest outlet and 24.9 mm
// BELOW the outlet face, and the exhaust discharges upward, so the bay is
// beside and under the plume rather than in it. The cable then climbs to the
// hinge inside the rail, with solid plastic between it and the plenum.
// BOTH left bays are used internally - display above, keyboard below - which
// means NO opening is cut through the left rail at all. The connectors sit at
// |x| 113.45, already inside the board chamber, and the chamber runs out to
// |x| 129, so there is a 15.55 mm clear strip between each connector and the
// rail for a cable to run in. Internal use does not need the bay cutout that
// an external card would; it needs two pass-throughs, one per leaf.
//
// The right-hand pair uses two close inboard card guides opening outboard into
// one connected rear-open step carried straight through the rear face of the
// case (flat shelf z = 56.36..131.06, y = 0..20.00; outer lip z = 53.36..134.06,
// y_front = 23.00 with 6.0 mm outer corners leaving a 5.80 mm flat outer beam),
// swept continuously around top, front-beam (left), and bottom edges with a
// 1.5 mm inner concave + 3.0 mm outer convex S-fillet, giving unobstructed
// rear+side plug access to the recessed cards while preserving the continuous
// 8.80 mm front rail beam and a 12 mm inboard cradle inside board_cav.
bay_internal_sides = ["left"];
bay_external_sides = ["right"];
bay_cut_external   = true;
bay_cable_strip    = board_cav_x - mb_size[0]/2;      // 15.55

bay_usbc_y       = y_pcb + pcb_t + usbc_rec_ch;         // 12.00 (plug CL)
bay_card_y0      = bay_usbc_y - card_plug_y;            // 8.485
bay_card_y1      = bay_card_y0 + card_size[2];          // 15.285
bay_guide_z      = card_size[0] + 2*clr_slip;           // 30.80
bay_tall_card_extra = 1.80;                             // extra -Y tunnel relief for taller cards (e.g. Ethernet)
bay_guide_y0     = bay_card_y0 - 0.25 - bay_tall_card_extra; // 6.435 (9.25 tunnel; 4.035 cradle floor + 2.40 wall)
bay_guide_y1     = bay_card_y1 + clr_slip;              // 15.685 (< y_comp=16.15)
bay_proud_lip    = 1.0;                                 // proud card end inside outer step
bay_step_x       = bay_card_x1 - bay_proud_lip;         // 146.92 (17.92 guide, 9.48 step)
bay_well_y0      = 0.0;                                 // carried through rear face
bay_well_y1      = bay_usbc_y + 8.0;                    // 20.00 (8.80 mm front rail beam)
bay_well_y_h     = bay_well_y1 - bay_well_y0;           // 20.00
bay_well_flare_z  = 0.15;                               // slight guide relief before inner fillet
bay_well_r_in     = 1.5;                                // concave XZ fillet at inner step wall
bay_well_r_out    = 3.0;                                // convex XZ fillet at outer right edge
bay_well_r_y      = 3.0;                                // concave YZ fillet into front rail beam
bay_well_z_in0    = bay_z[0] - bay_guide_z/2 - bay_well_flare_z; // 57.86 inner arc tangent
bay_well_z_in1    = bay_z[1] + bay_guide_z/2 + bay_well_flare_z; // 129.56 inner arc tangent
bay_well_z0       = bay_well_z_in0 - bay_well_r_in;     // 56.36 flat floor of well
bay_well_z1       = bay_well_z_in1 + bay_well_r_in;     // 131.06 flat ceiling of well
bay_well_outer_z0 = bay_well_z0 - bay_well_r_out;       // 53.36 outer lip tangent (x = -shell_w/2)
bay_well_outer_z1 = bay_well_z1 + bay_well_r_out;       // 134.06 outer lip tangent (x = -shell_w/2)
bay_well_outer_y1 = bay_well_y1 + bay_well_r_out;       // 23.00 outer lip tangent on front beam
bay_cradle_x0    = mb_size[0]/2 + 3.55;                 // 117.00 (clears PCB tabs & bosses)
bay_cradle_y1    = 15.50;                               // clears divider plane y_comp
bay_cradle_cheek = 2.20;
bay_cradle_z0    = bay_z[0] - bay_guide_z/2 - bay_cradle_cheek; // 55.81
bay_cradle_z1    = bay_z[1] + bay_guide_z/2 + bay_cradle_cheek; // 131.61

// Expansion-card alignment rails on top & bottom walls of both right bays
// (matched to Framework ExpansionCard.scad & Printable Case bottom_cover_r_full).
// 45 deg lower slope prints support-free on y = 0 (+Y up); 1.5 mm X tapers
// at both ends guide cards smoothly into the grooves without snagging.
bay_rail_protrude = 1.00;                                  // inward from 30.80 wall (28.80 tip-to-tip)
bay_rail_y1       = bay_card_y0 + card_rail_h - 0.13;      // 12.605 (0.13 below groove ceiling 12.735)
bay_rail_tip_h    = 0.22;                                  // vertical flat at rail tip
bay_rail_y_tip0   = bay_rail_y1 - bay_rail_tip_h;          // 12.385
bay_rail_y0       = bay_rail_y_tip0 - bay_rail_protrude;   // 11.385 (exact 45 deg underside slope)
bay_rail_x        = [122.0, 144.5];                        // spans cradle (122..129) + rail (129..144.5)
bay_rail_taper    = 1.50;                                  // lead-in X taper at both ends

// Rear-open access windows behind both right expansion bays (y = 0..bay_guide_y0)
// so seated cards are visible from the back and have thumb/finger purchase for
// removal, stopping at board_cav_x for the full 30.80 mm height while extending
// the middle half (15.40 mm centered in Z) further inboard to bay_card_x0 (115.92)
// flush with the inner end of the card for a finger grip.
bay_rear_open     = true;
bay_rear_open_x0  = board_cav_x;                           // 129.00 (18.92 of 32.00 mm card exposed)
bay_rear_open_r   = 3.0;                                   // inboard XZ corner radius (matches bay_well_r_out)
bay_rear_grip_z   = bay_guide_z / 2;                       // 15.40 (middle half of 30.80 bay)
bay_rear_grip_x0  = bay_card_x0;                           // 115.92 (flush with inner card face)
bay_rear_grip_r   = 4.0;                                   // inboard finger-slot corner radius

disp_bay_side   = "left";
disp_bay_x      = side_x(disp_bay_side) * mb_size[0]/2;   // +113.45
disp_bay_z      = bay_z[1];                               // the upper pair
disp_bay_dx     = min(abs(disp_bay_x - exh_cx[0]), abs(disp_bay_x - exh_cx[1]));
disp_bay_dz     = exh_z - disp_bay_z;                     // +ve = bay is below

// The panel's USB-C is specified 88.75 mm "from the panel's left edge" and
// the plug extends leftward. Routing to a LEFT bay only makes sense if that
// left is the viewer's left - otherwise the cable would cross the full 308 mm
// of panel to get here - so this decision settles the convention by
// elimination rather than leaving it open. [INFERRED, but strongly.]
kbd_bay_side    = "left";
kbd_bay_x       = side_x(kbd_bay_side) * mb_size[0]/2;
kbd_bay_z       = bay_z[0];                               // the lower pair

// Keyboard cable: bay -> down the clear strip -> open-top base trench under the
// pack & folded tray (rear and front base walls stay sealed at wall_t = 2.40 mm)
// -> straight up through the tray floor opening into the tray's cable trough.
// Wide open in Z (kbd_cable_z0..ledge_h) and fore-aft (y = 2.40..78.89) so a
// pre-terminated USB-C cable has slack and never pinches when folded closed.
cable_x         = side_x("left") * 117.0;   // centred between ks_boss (102.4) and kbd_hinge (131.6)
kbd_cable_w     = 27.0;                     // [SPEC] passes right-angle USB-C plug overmould (2x 13.5)
kbd_cable_z0    = wall_t + 0.7;             // 3.10 trench floor (10.45 deep open up to ledge_h 13.55)
// (kbd_cable_y is set below, once closed_t exists.)
// (clearance checks live with the kickstand, below, which they depend on.)

lcd_usbc_cx     = side_x("left") * (lcd_module[0]/2 - lcd_usbc_x);   // +65.25
lcd_usbc_cz     = scr_rise + wall_t + lcd_usbc_y;
disp_cable_rise = disp_bay_z - lcd_usbc_cz;
disp_cable_run  = abs(disp_bay_x - lcd_usbc_cx);

// The M.2 2230 card hangs 25.2 mm past the board's +x edge into the RIGHT
// rail (-x case): 22 mm width runs along Z, 30 mm length runs along X with the
// boss at its outboard end (plus 5.0 mm past the boss OD for U.FL coax). The
// pocket opens straight through to the front face (hidden behind the closed
// screen) for card tilt-in, M2 screw access, U.FL snaps, and bed printability.
wifi_z          = mb_z(wifi_boss[1]);
wifi_pocket_x   = mb_cx_range(mb_size[0]/2 - 4,
                              wifi_boss[0] + wifi_boss_od/2 + 5.0); // [-146.65, -109.45]
wifi_pocket_z   = [wifi_z - wifi_card[0]/2 - 2.25,
                   wifi_z + wifi_card[0]/2 + 2.25]; // [29.13, 55.63], clears lower bay
wifi_pocket_r   = 2.5;                   // XZ corner radius; clears card & fattens wall to bay well
wifi_in_rail    = -wifi_pocket_x[0] > board_cav_x;
wifi_side       = side_of(wifi_pocket_x[0]);
wifi_clears_div = (wall_t + wifi_boss_h + 0.8 + 1.0) < y_comp; // card 0.8 + M2 head 1.0
// Does the body's top plenum clear the exhaust face, which stands proud of
// the PCB edge?
exh_clear_h     = body_h - wall_t - exh_z;

// Pack position and battery connector.
bat_z0          = mb_z0 + bat_over_mb_z;
bat_z1          = bat_z0 + bat_size[1];
bat_over_fan_clear = mb_z1 - bat_z1;   // board height left uncovered at the top
bat_conn_cx     = mb_cx_range(mb_bat_conn_x[0], mb_bat_conn_x[1]); // [+79.25, +102.95]
bat_conn_cz     = [mb_z(mb_bat_conn_y[0]), mb_z(mb_bat_conn_y[1])]; // [31.46, 39.66]
emerg_pwr_cx    = mb_cx(mb_pwr_sw[0]);   // -101.95 (right side, cover_right)
emerg_pwr_cz    = mb_z(mb_pwr_sw[1]);    //  131.65 (above battery & top tabs)
bat_ear_z_min   = bat_z0 - bat_ear_protrude;
bat_tab_z_max   = bat_z1 + bat_tab_protrude;   // 123.46, tip of top retention tabs

// --- Folded stack ----------------------------------------------------------
closed_gap      = 1.0;                   // air between folded layers
y_scr0          = body_t + closed_gap;                 // screen rear face, closed
y_scr1          = y_scr0 + scr_outer_t;
y_kbd0          = y_scr1 + closed_gap;                 // keyboard tray rear face
closed_t        = y_kbd0 + kbd_tray_t;                 // 88.34 total folded depth

// --- Hinge axes ------------------------------------------------------------
// THE DISPLAY DOES NOT FLIP. Its back faces the battery/mainboard stack and
// its glass faces forward, in use and folded shut alike. Shut, the keyboard
// tray folds over the glass with the keys pointing at it - which is exactly a
// laptop's closed position, rim to bezel.
//
// So the panel is the machine's front face, hinged along its top edge. The
// hinge is a SERVICE joint: it lets the whole display swing up and out of the
// way to reach the front cover, without unplugging the USB-C that carries its
// power, video and touch. It is not a viewing-angle adjustment - see the
// swing analysis below, which is unwelcome but honest.
//
// This also retires the problem that dominated the previous pass. A panel
// that flipped 180 deg needed 180 deg of hinge and the Framework kit stops at
// 165.8; a panel that stays put needs almost none. The 165.8 limit is now
// slack, not a constraint.
//
// AXIS PLACEMENT is still set by where the knuckle can physically live. It is
// 14.15 mm through, the panel is a solid glass slab 308 of the case's 312.8 mm
// wide, and the screen housing has 2.4 mm of material outboard of it - so
// there is nowhere in the screen's OUTLINE to put it. What the screen does
// have, at the x where the hinges go, is the void beside the rear bump:
// outboard of x = +/-65.25 the bump is absent and there is 11.34 mm of clear
// depth behind the panel. So the axis sits:
//
//   in Y   on the panel's rear face plane, with the knuckle straddling it -
//          rear half in the body's top rail, front half in that screen void;
//   in Z   one knuckle-radius below the body's top, so nothing stands proud.
scr_hinge_y     = y_scr0;                            // 36.05 from the rear face
scr_hinge_z     = body_h - hinge_envelope_t/2;       // 144.08
// --- Axis to bolt row, from the STEP (corrected) ----------------------------
// [FW-STP] 13_5_hinge_l_assy.stp and 13_5_hinge_R_assy.stp, after fixing the
// 0.E0 float-parsing bug in tools/stp_cylinders.py. The previous 22.80 / 10.40
// figures were artifacts of that bug.
//
// BASE_BRK is a 1.0 mm flat plate in XZ (screw axis along Y, normal to body
// front), with its bolt row 18.55 mm in-plane (-Z) from the pivot axis and
// 2.20 mm behind the pivot in Y on both sides (matching the physical 4.0 kg kit).
// Because the flange stands vertically near the front face rather than 22.80 mm
// back, 27.60 mm (L/R) of solid rail sits behind the land instead of a
// 7 mm web.
scr_hinge_x_out = shell_w/2 - 2.20;                      // 154.20 (2.2 mm outer lip)
hinge_pad_need  = hinge_base_span + hinge_insert_od;     // 23.10 along x
hinge_row_x1    = scr_hinge_x_out - hinge_flange_out;    // 151.50
hinge_row_x0    = hinge_row_x1 - hinge_base_span;        // 132.00
hinge_row_fits  = hinge_row_x0 - hinge_insert_od/2 > board_cav_x
                  && hinge_row_x1 + hinge_insert_od/2 < shell_w/2 - 1.5;

scr_land_y_l    = scr_hinge_y - hinge_axis_to_face_l;    // 27.60 (L, matched to R)
scr_land_y_r    = scr_hinge_y - hinge_axis_to_face_r;    // 27.60 (R 0.90 mm joggled bracket)
scr_land_y      = min(scr_land_y_l, scr_land_y_r);
scr_land_z      = scr_hinge_z - hinge_axis_inplane;      // 140.125
scr_land_alt_z  = scr_hinge_z + hinge_axis_inplane;      // 177.225, outside the body
scr_land_ok     = scr_land_z - hinge_flange_below > wall_t
                  && scr_land_z < body_h - wall_t;

// Full 5.0 mm inserts sit in 27.60 mm (L/R) of solid rail.
scr_insert_len  = hinge_insert_len;                      // 5.0
scr_web_behind  = scr_land_y - scr_insert_len;           // 22.60 mm (L/R symmetric)

// Three-zone stepped pocket (traced from STEP):
// 1. Shallow flange shoulder recess (locates BASE_BRK against a shoulder)
scr_flange_x    = [scr_hinge_x_out - hinge_base_w_real - clr_slip,
                   scr_hinge_x_out + clr_slip];          // [129.0, 154.6]
scr_flange_z    = [scr_land_z - hinge_flange_below - clr_slip,
                   scr_land_z + hinge_flange_above + clr_slip]; // [136.925, 143.425]
// 2. Narrow rivet-arm relief along outboard edge (-0.3 clears joggle bend)
scr_arm_x       = [scr_hinge_x_out - hinge_arm_w - clr_slip,
                   scr_hinge_x_out + clr_slip];          // [147.8, 154.6]
scr_arm_z       = [scr_land_z + hinge_flange_above - 0.3, scr_hinge_z + 0.5];
scr_arm_y0      = scr_hinge_y - hinge_arm_depth;         // 25.30
// 3. Full-span knuckle & barrel swing clearance (clears 0..165.8 deg)
scr_knuckle_x   = [scr_hinge_x_out - hinge_total_span_x - clr_slip,
                   scr_hinge_x_out + clr_slip];          // [108.0, 154.6]
scr_knuckle_y0  = scr_hinge_y - hinge_sweep_back;        // 21.50 (clears 22.07 min)
scr_knuckle_z0  = body_h - 9.95;                         // 158.80: clears LCD_BRK sweep & stays above pack_cav (158.35)
scr_shaft_y0    = scr_hinge_y - 3.0;                     // 26.80 (clears static AXIS shaft y=27.20)
scr_shaft_z0    = body_h - 11.25;                        // 157.50: clears static AXIS shaft z=157.93
scr_knuckle_y   = [scr_knuckle_y0, scr_hinge_y];
// Distance from the axis down to the panel's bottom edge - the swinging arm.
scr_arm         = scr_outer_h - hinge_envelope_t/2;  // 129.73

// Right-hand bay clearance checks (after scr_flange_z & body_t exist).
bay_well_wifi_wall = norm([(wifi_pocket_x[0] + wifi_pocket_r) - (-bay_step_x - bay_well_r_in),
                           (wifi_pocket_z[1] - wifi_pocket_r) - bay_well_z_in0])
                     - bay_well_r_in - wifi_pocket_r;
bay_clears_div   = bay_guide_y1 < y_comp && bay_cradle_y1 < y_comp;
bay_clears_wifi  = (bay_z[0] - bay_guide_z/2 > wifi_pocket_z[1] + 2.0)
                   && (bay_well_wifi_wall >= 1.2)
                   && (bay_cradle_z0 > wifi_pocket_z[1]);
bay_clears_hinge = bay_well_z1 < scr_flange_z[0] - 5.0
                   && bay_well_outer_z1 < scr_flange_z[0] - 2.5;
bay_walls_ok     = bay_guide_y0 >= wall_t + 4.0
                   && (body_t - bay_well_y1) >= 8.0
                   && (body_t - bay_well_outer_y1) >= 5.0
                   && (bay_well_r_in + bay_well_r_out) < (shell_w/2 - bay_step_x - 2.0)
                   && (bay_well_y1 - bay_well_r_y) > bay_guide_y1 + 1.0
                   && bay_well_r_y > bay_well_r_in;
bay_web_z        = (bay_z[1] - bay_guide_z/2) - (bay_z[0] + bay_guide_z/2);
bay_clears_pcb   = bay_cradle_x0 > mb_size[0]/2 + 3.0;
bay_rails_ok     = bay_rail_x[0] >= bay_cradle_x0 + 2.0
                   && bay_rail_x[1] <= bay_step_x - 2.0
                   && bay_rail_x[1] <= bay_card_x1 - card_rail_end - 1.5
                   && (bay_guide_z - 2*bay_rail_protrude) > (card_size[0] - 2*card_rail_depth + 0.30)
                   && (bay_guide_z - 2*bay_rail_protrude) < (card_size[0] - 1.0)
                   && bay_rail_y1 < bay_card_y0 + card_rail_h - 0.08
                   && bay_rail_y0 > bay_guide_y0 + 1.0;

// KEYBOARD: axis at the tray's mid-thickness, sitting on the ledge's top face.
// Here the knuckle is half-buried in the ledge, which is solid, so the swing
// relief that the tray needs anyway is also the knuckle's pocket.
// Axis at the tray's FRONT-bottom edge, not its mid-thickness. With the axis
// in the middle of the tray, the tray's inboard corners sweep a disc of its
// half-thickness - 11.95 - straight through the ledge, and the relief that
// needs swallows the hinge's inner bolt hole at 10 mm whole. Pivoting on the
// front edge sends the whole sweep UP and BACK instead, so the only relief
// left is for the knuckle, and both holes land on solid ledge.
//
// It costs rake: the tray now lands on the axis height rather than half a
// thickness below it, so it tips 5.26 deg instead of 0.84. That is still a
// normal keyboard angle, and it is the cheapest of the ways out.
kbd_hinge_y     = closed_t;                 // 82.09 = ledge_y1, its front edge
kbd_hinge_z     = ledge_h;                   // 13.95
// Tray runs from its hinge up to the top of the body, so that folded shut it
// covers the panel completely - including the hinge band above the glass.
// That makes it taller than the keyboard needs, and the spare is a blank lip.
kbd_tray_h      = max(kbd_size[1] + 2*wall_t, body_h - kbd_hinge_z);   // 137.20

// Forward ledge at the bottom carrying the keyboard hinge. It runs out to the
// folded package's front face, so the closed object is a clean slab and the
// keyboard's front edge is protected by plastic rather than exposed.
ledge_y1        = closed_t;                  // 88.34
// Relief so the tray can swing down past the ledge instead of into it. Sized
// to clear the knuckle too, which is the larger of the two.
kbd_swing_r     = kbd_hinge_knuckle_d/2 + clr_slip;      // 4.20, knuckle only

// Keyboard bolt pad, same row-along-the-axis arrangement on the ledge top.
// Its y is more constrained than the display's: the swing relief scoops the
// ledge back to kbd_hinge_y - kbd_swing_r, so the row has to sit behind that
// or its bores open into thin air. That sets a floor on the axis-to-row
// distance which the measurement has to clear.
// Base leaf lies in a 3.575 mm recess (2.075 half-gap + 1.50 leaf) in the
// ledge top, extending back from the axis, so the folded tray can still sit
// flat on the ledge despite the 4.15 mm closed gap between facing leaves. The
// recess is only as wide as the leaf; the knuckle needs the full 18 and gets
// its own relief.
kbd_recess_y    = [kbd_hinge_y - kbd_hinge_leaf[0], kbd_hinge_y];   // 58.09..82.09
kbd_recess_z    = kbd_hinge_z - kbd_leaf_seat_off;                  // 9.975 (3.575 deep: 2.075 half-gap + 1.50 leaf)
// Base leaf centre, as an absolute case x on the +x side.
kbd_leaf_cx     = kbd_leaf_from_outboard
                  ? kbd_hinge_x_out - kbd_leaf_from_end
                  : kbd_hinge_x_out - kbd_hinge_span_axis + kbd_leaf_from_end;
kbd_hinge_cx    = kbd_hinge_x_out - kbd_hinge_span_axis/2;   // hinge centre
kbd_bore_y      = [for (r = kbd_hinge_hole_r) kbd_hinge_y - r];     // 72.09, 62.09
// Open-top cable trench in the left base; front base wall stays sealed at wall_t.
kbd_cable_y     = [wall_t, ledge_y1 - wall_t];  // 2.40..78.89 (2.40 sealed front wall)

// ---------------------------------------------------------------------------
// Keyboard tray
//
// Modelled in the CLOSED pose, in case coordinates, so it shares a frame with
// the body and the assembly view can show the real part rather than a proxy.
//
// Which way round the keyboard sits in it is an ergonomic choice with a clear
// answer. The hinge end becomes the REAR when the tray folds down, so putting
// the keyboard at the hinge end leaves the spare 24 mm at the far end - under
// the user's hands. That is a palm rest. The other way round puts a blank
// strip between the screen and the keyboard and pushes the keyboard further
// from a touchscreen you have to reach.
// ---------------------------------------------------------------------------
y_kbd1          = y_kbd0 + kbd_tray_t;            // 82.09, becomes the underside
tray_floor_in   = y_kbd1 - wall_t;                // 79.69, keyboard sits here
kbd_case_top_y  = tray_floor_in - kbd_recess;    // palm rest, level with the
                                                  // keyboard's case top
tray_rim_y      = tray_floor_in - kbd_h_max;     // = y_kbd0, level with the
                                                  // tallest point on the board

// The moving leaf goes on the tray's BOTTOM face, not its front face. Both
// put the leaf in a 3.575 mm recess (2.075 half-gap + 1.50 leaf), and the bottom
// face carries the M3 insert UPWARD into the solid hinge end of the tray, where
// a local boss costs nothing (vs passing through a 2.4 mm floor into the keys).
kbd_boss_top_z  = kbd_hinge_z + kbd_leaf_seat_off + kbd_hinge_insert_len + 1.0;

// --- The K3's USB-C port -------------------------------------------------
// [MEASURE] centred on the keyboard's back edge, bottom edge 6.51 above the
// desk - so 6.51 above the tray floor, since the keyboard sits on it.
//
// Centred is the awkward part. The body's cable channel comes down the clear
// strip beside the board at x 120, and the port is at x 0, so the cable has
// to cross 120 mm. It does that INSIDE the tray, in a trough behind the
// keyboard, and crosses into the body at the hinge - where the two parts are
// closest and the cable barely flexes, which is where a laptop puts it too.
//
// The port also sets how far forward the keyboard has to sit. A straight
// plug needs ~24 mm behind the back edge and a right-angle ~13, against the
// 6.1 the hinge bosses alone would have left. 13 it is, which costs 6.9 mm
// of palm rest and makes a RIGHT-ANGLE PLUG a requirement, not a preference.
kbd_port_x      = 0.0;                            // [MEASURE] centred
// [MEASURE] 4.65 above the keyboard's underside with the bottom case off,
// measured directly rather than derived. Worth decoupling: it had been
// inferred as 6.51 - kbd_drop = 4.51, and the 0.14 difference says the drop
// is nearer 1.86 than the stated 2.0. Within rounding on either figure, and
// nothing downstream cares - but the port no longer depends on which is
// right, and kbd_drop is now the softer of the two numbers.
// Desk-referenced like kbd_h_max, so the standoff is already in it.
kbd_port_above  = 4.65;
kbd_port_y_bot  = tray_floor_in - kbd_port_above;
kbd_port_h      = 3.2;                            // [SPEC] USB-C receptacle
kbd_plug_depth  = 13.0;                           // [GUESS] right-angle plug

kbd_z0          = max(kbd_boss_top_z + 1.0,
                      kbd_hinge_z + wall_t + kbd_plug_depth);   // 29.35
kbd_z1          = kbd_z0 + kbd_size[1] + 2*kbd_clr_xy;             // 139.75
tray_palm_z     = [kbd_z1, kbd_hinge_z + kbd_tray_h - wall_t];     // 24.0 mm
tray_wall_chamfer = 30.0;                         // side-wall taper length into palm rest
tray_palm_r     = 6.0;                            // front palm-rest top-edge wrist fillet
tray_fits_kbd   = kbd_z1 + wall_t <= kbd_hinge_z + kbd_tray_h;

// The moving leaf sits at the inboard of the two leaf positions, since the
// base leaf took the outboard one.
kbd_leaf_move_cx = kbd_leaf_from_outboard
                   ? kbd_hinge_x_out - kbd_hinge_span_axis + kbd_leaf_from_end
                   : kbd_hinge_x_out - kbd_leaf_from_end;

// Cable trough behind the keyboard: the plug's room and the 120 mm lateral
// run to the hinge, in one feature. Stops short of the hinge bosses in x.
kbd_trough_x    = 125.0;
// Derived from the port rather than hardcoded, so it follows if the standoff
// changes: 4 mm of room below the port and 3 above.
kbd_trough_y    = [kbd_port_y_bot - kbd_port_h - 3.0, kbd_port_y_bot + 4.0];
kbd_trough_z    = [kbd_hinge_z + wall_t, kbd_z0];

// Where the cable crosses from tray to body: an internal drop through the
// tray bottom (z = tray_z0) directly above the body's open-top base trench.
// The outer front face (y = tray_floor_in..y_kbd1) stays completely sealed.
kbd_pass_x      = [cable_x - kbd_cable_w/2, cable_x + kbd_cable_w/2];

// Tray split. 312.80 wide, so the same centreline seam as the body, tied by
// bars in the two regions that are solid right through. They sit at
// different y: the low one has to dodge the cable trough, the high one lives
// in the palm rest, which only exists forward of 67.69.
tray_spine      = [7.0, 5.0];                     // bar cross-section
tray_spine_span = 120.0;
tray_spine_lo_z = [kbd_hinge_z + 2.0, kbd_hinge_z + 2.0 + tray_spine[1]];
tray_spine_hi_z = [tray_palm_z[0] + 6.0, tray_palm_z[0] + 6.0 + tray_spine[1]];
tray_spine_lo_y = [59.5, 59.5 + tray_spine[0]];   // below the trough
tray_spine_hi_y = [70.0, 70.0 + tray_spine[0]];   // in the palm rest
kbd_pad_clear   = min(kbd_hinge_hole_r) - kbd_hinge_insert_od/2 > kbd_swing_r
                  && min(kbd_bore_y) - kbd_hinge_insert_od/2 > body_t
                  && (kbd_recess_z - kbd_hinge_insert_len) >= wall_t
                  && (kbd_hinge_z + kbd_leaf_seat_off + kbd_hinge_insert_len) <= kbd_z0 - wall_t;

// --- Opening angles --------------------------------------------------------
stand_lean      = 0;                         // the body stands plumb
scr_tilt_use    = 0;                         // the panel's working position

// The keyboard swings from flat against the panel to flat on the desk. The
// hinge axis sits kbd_hinge_z up and the tray's own half-thickness is
// kbd_tray_t/2, so the tray lands slightly nose-down - which is rake, in the
// direction a keyboard wants it.
kbd_rake_deg    = asin(kbd_hinge_z/kbd_tray_h);
kbd_open_deg    = 90 + kbd_rake_deg;
kbd_hinge_ok    = kbd_open_deg <= hinge_open_max;
// Total rake under the hands: the tray's plus the keyboard's own 2.75 mm.
kbd_rake_total  = kbd_rake_deg + asin(kbd_rake/kbd_size[1]);

// --- How far the display can actually swing --------------------------------
// Worth computing rather than assuming, and the answer is: in use, barely.
//
// The panel's bottom-front corner swings forward on a 129.73 mm arm, and the
// folded-down keyboard is sitting 13 mm in front of it. Those two facts settle
// it before any choice is made.
//
// Open-tray envelope: the tray lies on the desk from its hinge forward, so it
// occupies everything ahead of y = kbd_hinge_y - kbd_tray_t/2 below
// z = kbd_hinge_z + kbd_tray_t/2.
kbd_open_y0     = kbd_hinge_y - kbd_tray_t/2;        // 64.44
kbd_open_z1     = kbd_hinge_z + kbd_tray_t/2;        // 25.90

function scr_corner_y(a) = scr_hinge_y + scr_outer_t*cos(a) + scr_arm*sin(a);
function scr_corner_z(a) = scr_hinge_z + scr_outer_t*sin(a) - scr_arm*cos(a);
function scr_clear(a) = scr_corner_y(a) <= kbd_open_y0
                        || scr_corner_z(a) >= kbd_open_z1;
// Largest whole degree still clear of the folded-down keyboard.
scr_tilt_max    = len([for (a = [0:1:60]) if (scr_clear(a)) a]) > 0
                  ? max([for (a = [0:1:60]) if (scr_clear(a)) a]) : 0;
// ... and whether the sweep is continuous from closed, which is the question
// that matters: a corridor that reopens at high angle is no use if the panel
// cannot get there.
scr_tilt_scan   = 90;
scr_tilt_block  = [for (a = [0:1:scr_tilt_scan]) if (!scr_clear(a)) a];
scr_tilt_blocked = len(scr_tilt_block) > 0;
scr_tilt_use_max = scr_tilt_blocked ? min(scr_tilt_block) - 1 : scr_tilt_scan;
scr_tilt_reopen = scr_tilt_blocked ? max(scr_tilt_block) + 1 : 0;

// With the keyboard swung clear - which is what service means - nothing is in
// the way but the ledge, and the panel's corner rises as it goes, so the full
// hinge travel is available.
scr_service_deg = hinge_open_max;

// ---------------------------------------------------------------------------
// Standing stability
//
// This is the cost of the architecture and it deserves arithmetic, not
// optimism. A clamshell cannot fall over. A 137 mm slab carrying a 900 g
// display 265 mm in the air, with a TOUCHSCREEN the user is invited to poke,
// absolutely can.
//
// Model: the body stands plumb on its own flat underside, which runs the full
// closed_t from the rear face to the front of the keyboard ledge. It tips
// FORWARD about that front edge and BACKWARD about the kickstand foot. Masses
// are lumped at the body's and the display's centroids, in body coordinates
// (y forward from the rear face, z up from the desk). Approximate - the
// ledge's own mass is ignored, which is conservative for backward tipping
// because the ledge sits forward of the centroid.
// ---------------------------------------------------------------------------
mass_mb         = 0.330;                 // [GUESS] kg, board + heatsink + fan
mass_bat        = 0.215;                 // [SPEC]  kg, 55 Wh pack
mass_body_shell = 0.500;                 // [GUESS] kg, printed body + cover + divider
mass_body       = mass_mb + mass_bat + mass_body_shell;

scr_mass_panel  = 0.671;                 // [MEASURE] kg, panel alone, no cable (671 g)
scr_mass_shell  = 0.20;                  // [GUESS] kg, printed screen housing
scr_mass_cable  = 0.02;                  // [GUESS] kg, cable carried in the screen
scr_mass        = scr_mass_panel + scr_mass_shell + scr_mass_cable;

mass_kbd_tray   = 0.150;                 // [GUESS] kg, printed tray
mass_kbd_total  = kbd_mass + mass_kbd_tray;
mass_standing   = mass_body + scr_mass;  // the keyboard rests on the desk

com_body_y      = body_t/2;
com_body_z      = body_h/2;

// The panel hangs on the front of the body in its working position, so its
// centroid is low and barely ahead of the body's. This is the one place the
// no-flip layout pays a dividend instead of charging for one: the heaviest
// single item in the machine sits at mid-height rather than 200 mm up.
com_scr_y       = scr_hinge_y + scr_outer_t/2;
com_scr_z       = scr_rise + scr_outer_h/2;
scr_top_y       = scr_hinge_y + scr_outer_t/2;
scr_top_z       = body_h;                // the panel's top IS the body's top
scr_within_base = scr_top_y <= closed_t;

com_y           = (mass_body*com_body_y + scr_mass*com_scr_y)/mass_standing;
com_z           = (mass_body*com_body_z + scr_mass*com_scr_z)/mass_standing;

// Forward tipping needs no help: the base runs out to closed_t under the
// keyboard ledge, and the keyboard tray lying on the desk anchors it further.
tip_fwd_arm     = closed_t - com_y;
tip_fwd_N       = mass_standing*9.81*(tip_fwd_arm/1000)/(scr_top_z/1000);

// Backward tipping is the real one, because this is a TOUCHSCREEN and the
// natural way to use it is to push it away from you. Bare, with nothing behind
// the rear face:
tip_back_bare_N = mass_standing*9.81*(com_y/1000)/(scr_top_z/1000);

// Design target: how hard you can poke the top of the screen before it goes
// over. 10 N is a kilo - well past anything you would do to a touchscreen on
// purpose. It is affordable here only because the panel stays low; when it
// was flipping up to 273 mm the same feet bought a third of this.
// Kickstand length is pinned to the 15 mm reference rise so existing feet
// remain unchanged when scr_rise_extra moves to 18 mm (9.82 N tip resistance).
stand_poke_N      = 10.0;
ks_ref_rise_extra = 15;
ks_ref_top_z      = ledge_h + clr_slip + ks_ref_rise_extra + scr_outer_h;
ks_reach          = stand_poke_N*ks_ref_top_z/(mass_standing*9.81) - com_y;
tip_back_N        = mass_standing*9.81*((com_y + ks_reach)/1000)/(scr_top_z/1000);

// Kickstand: two flip-out feet, pivoting at the bottom REAR edge and swinging
// a full 180 deg - stowed they lie flush in slots in the underside, deployed
// they lie flat on the desk behind. Flat at both ends of the travel, so there
// is no angle to hold and nothing to collapse; they are outriggers against a
// poke, nothing more.
//
// An earlier pass ran them up the REAR face instead. That put the tracks
// straight through the mainboard's own mounting bosses, and there is no x
// where they fit: the bosses sit at +/-111 and the M.2 card's boss at +138.65
// leaves no 17 mm window on the right. The underside is empty by comparison -
// the only thing down there is the spine bar on the centreline - and it has
// the side benefit of leaving the whole rear face free for intake.
ks_leg_w        = 16.0;
ks_leg_t        = 8.0;
// Pin sits one half-thickness in from the rear face, so the foot's round end
// finishes flush with it rather than standing proud of the closed package.
ks_pivot_y      = ks_leg_t/2;
ks_pivot_z      = ks_leg_t/2;
ks_leg_len      = ks_reach + ks_pivot_y;
ks_deploy_deg   = 180;
ks_rod_d        = 3.0;                   // steel pivot pin, one per leg
// Moved inboard from 120 -> 100 -> 89: at 100 ks_boss stops at 113.4, leaving
// only 18.2 mm to kbd_hinge (131.6). 89 stops ks_boss at 102.4, opening 29.2 mm
// for the 27.0 mm wide right-angle USB-C cable channel while still clearing
// the spine bar (75.0). A 178 mm stance on a 312.8 body is ample laterally -
// the tipping analysis above is fore-and-aft, not sideways.
ks_track_x      = 89.0;
ks_track_w      = ks_leg_w + 2*clr_slip;           // slot width
ks_track_d      = ks_leg_t + clr_slip;             // slot depth
ks_slot_y1      = ks_pivot_y + ks_leg_len + clr_slip;
ks_boss_cheek   = 5.0;                             // cheek width either side of slot
ks_boss_h       = ks_track_d + wall_t;             // 10.8, clears mb_z0 (30.46)
ks_pin_blind    = 4.0;                             // blind depth in outboard cheek (inboard opens to board_cav)
ks_stows        = ks_slot_y1 <= closed_t;
ks_pin_above_floor = (ks_pivot_z - (ks_rod_d + clr_hinge)/2) >= wall_t;
ks_leg_wall_ok  = (ks_leg_t - (ks_rod_d + clr_slip))/2 >= 2.0;

// Kickstand retention magnets (4x total: 1 in each foot + 1 in each slot ceiling)
// Measured Gridfinity magnets: Ø5.95 x 1.75 mm; tight press-fit with clr_snug (0.10).
ks_mag_d        = 5.95;                            // [MEASURE] Gridfinity magnet OD
ks_mag_t        = 1.75;                            // [MEASURE] Gridfinity magnet thickness
ks_mag_bore_d   = ks_mag_d + clr_snug;             // 6.05 tight press-fit
ks_mag_bore_h   = ks_mag_t + 0.10;                 // 1.85 (0.10 recessed below flush)
ks_mag_y        = 56.0;                            // case Y centre (52 mm from pivot; forward of body_t)
ks_mag_ok       = (ledge_h - (ks_track_d + ks_mag_bore_h)) >= wall_t
                  && (ks_leg_t - ks_mag_bore_h) >= 4.0
                  && (ks_leg_w - ks_mag_bore_d)/2 >= 3.0
                  && (ks_mag_y - ks_mag_bore_d/2) > body_t + 10.0;

// Kickstand finger pull depression in base + matching grab lip on foot tip.
// Concave R25 scoop in YZ (19.2..43.6 deg overhang in +Y print orientation -> support-free).
ks_pull_len     = 9.0;                             // forward from ks_slot_y1 (67.88..76.88)
ks_pull_d       = 5.5;                             // upward depth from z=0 at slot mouth
ks_pull_r       = 25.0;                            // concave YZ scoop radius (<45 deg everywhere)
ks_grab_lip_t   = 2.2;                             // stowed-bottom grab lip thickness (z = 0..2.2)
ks_grab_depth   = 3.2;                             // fingernail catch recess depth inward from tip
ks_grab_ok      = (ledge_y1 - (ks_slot_y1 + ks_pull_len)) >= wall_t + 1.5
                  && (ledge_h - ks_pull_d) >= 6.0
                  && (ks_pivot_y + ks_leg_len - ks_grab_depth) > (ks_mag_y + ks_mag_bore_d/2 + 3.0)
                  && (ks_leg_t - ks_pull_d) >= wall_t;

// --- Vents -----------------------------------------------------------------
// No longer generic. The drawing has been read, so both fields are aimed at
// the hardware: the intake field covers the fan's R33 disc with a margin, and
// the exhaust field sits directly over the three outlets rather than being
// centred on the case for symmetry's sake. The fan is well left of centre, so
// a symmetric grille would have spent half its open area on nothing.
vents           = true;
vent_slot_w     = 4.0;                   // slot height in Z
vent_slot_l     = 36.0;                  // slot length in X
vent_pitch      = [42.0, 10.0];          // [x, z]
vent_margin     = 12.0;                  // how far the field oversails the fan

// Intake: deliberately NOT aimed at the fan. The 8 mm gap behind the board is
// one shared plenum, so air entering anywhere reaches the inlet, and spreading
// the field over the whole board cools the board as well as feeding the fan.
// Narrowing it onto the fan would trade general airflow for nothing.
vent_rear_x     = [-board_cav_x + 6, board_cav_x - 6];
vent_rear_z     = [max(wall_t + 14, fan_z_range[0] - vent_margin),
                   min(body_h - wall_t - 14, fan_z_range[1] + vent_margin)];
vent_covers_fan = vent_rear_x[0] <= fan_x_range[0] && vent_rear_x[1] >= fan_x_range[1];
vent_rear_nx      = floor((vent_rear_x[1] - vent_rear_x[0]) / vent_pitch[0]);
vent_rear_slot_x0 = -(vent_rear_nx * vent_pitch[0] - (vent_pitch[0] - vent_slot_l)) / 2; // -102.0
bay_rear_open_ok  = bay_rear_open_x0 >= board_cav_x
                    && bay_rear_open_x0 <= bay_step_x - 15.0
                    && -bay_rear_open_x0 <= vent_rear_slot_x0 - 10.0
                    && bay_rear_open_r >= 1.5
                    && bay_rear_open_r <= bay_guide_z/2 - 5.0
                    && bay_rear_open_r < (bay_step_x - bay_rear_open_x0)/2;
bay_rear_grip_boss_clr = min([
    for (b = mb_bosses) if (b[0] > 0)
        let(bx = mb_cx(b[0]), bz = mb_z(b[1]))
        for (zc = bay_z)
            let(cx = max(-bay_rear_open_x0, min(bx, -bay_rear_grip_x0 - bay_rear_grip_r)),
                cz = max(zc - bay_rear_grip_z/2 + bay_rear_grip_r,
                         min(bz, zc + bay_rear_grip_z/2 - bay_rear_grip_r)))
            norm([bx - cx, bz - cz]) - bay_rear_grip_r - mb_boss_od/2
]);
bay_rear_grip_ok  = bay_rear_grip_x0 >= mb_size[0]/2 + 2.0
                    && bay_rear_grip_x0 < bay_cradle_x0
                    && -bay_rear_grip_x0 <= vent_rear_slot_x0 - 10.0
                    && bay_rear_grip_z >= 14.0
                    && bay_rear_grip_z <= bay_guide_z - 12.0
                    && bay_rear_grip_r >= 2.0
                    && bay_rear_grip_r <= bay_rear_grip_z/2
                    && bay_rear_grip_boss_clr >= wall_t + 2.0;

// Exhaust duct and top grille: enclosed channel above the three exhaust
// outlets, plus a rear-plenum baffle blocking intake air from bypassing the fan.
duct_x_lo       = [exh_cx[0] - 2.0 - wall_t, exh_cx[0] - 2.0];   // [19.8, 22.2]
duct_x_hi       = [exh_cx[1] + 2.0, exh_cx[1] + 2.0 + wall_t];   // [91.0, 93.4]
duct_z0         = exh_z + 1.5;                                   // 143.49, clears real exhaust shroud (141.99)
duct_rear_y1    = y_pcb - mb_keepout_bot;                        // 8.70, seals intake plenum behind fan
vent_top_x      = [exh_cx[0], exh_cx[1]];
vent_top_y      = [4.0, y_comp - 1.5];   // only over the board chamber
vent_top_clear_rail = vent_top_x[0] > -board_cav_x && vent_top_x[1] < board_cav_x;

// ---------------------------------------------------------------------------
// Part splitting
//
// The body is 312.8 wide and still cannot be printed in one piece - rotating
// does not help (a 312.8 x 136.8 rectangle needs 318 mm of square bed at 45
// deg). One vertical seam on the centreline, same rule as v1: each hinge mount
// stays wholly within one half, so no joint carries hinge torque.
//
// What changed is that the seam got much easier. In v1 the keyboard and board
// covered the whole interior and there was almost nothing on the centreline to
// bite on; the ties had to be improvised into two scraps of dead volume. Here
// three ties fall out of parts the design needs anyway:
//
//   BOTTOM  steel spine bar in the solid ledge, blind slot each side. The
//           ledge is the one genuinely solid region in the body, and it is
//           right where the keyboard hinge feeds torque into the seam.
//   MIDDLE  the divider. It is one piece 253 mm wide, dropped into a slot
//           moulded round the pack chamber in BOTH halves, so it ties them in
//           shear over most of the height. No screws - the pack and the cover
//           trap it, and a plate in a slot is a better tie than a plate on
//           posts would have been.
//   FRONT   the cover, screwed into the flange, with its own seam staggered
//           40 mm off-centre so each cover piece bridges the body's joint.
//
// v1's under-board splice plate is gone; nothing lives under the board now,
// because there is no "under". A second flat spine bar at the top was drawn and
// then dropped: the only solid ground up there is the 8 x 9.65 mm rail above
// the pack chamber, and threading a 12 mm bar slot through it left 1 mm walls
// against both the chamber and the cover rebate. Instead, two Ø3.0 x 20 mm
// steel dowel pins key the top seam without thin walls: one in that top
// cover-flange rail and one in the centre-top divider stop block below it.
// ---------------------------------------------------------------------------
split_n         = 2;
spine_slot      = [12.0, 6.0];           // bar cross-section, laid flat
spine_span      = 150.0;                 // bar length; it only bridges the seam
spine_clr       = 0.30;                  // slip fit for bar stock
spine_bot_y     = [45.0, 45.0 + spine_slot[0]];
spine_bot_z     = [4.0, 4.0 + spine_slot[1]];
ks_clears_spine = ks_track_x - ks_track_w/2 > spine_span/2;
tray_palm_fillet_ok = (kbd_hinge_z + kbd_tray_h - tray_palm_r) > (tray_spine_hi_z[1] + spine_clr + 1.0)
                      && (kbd_case_top_y + tray_palm_r) < (y_kbd1 - 4.0);

// Keyboard cable channel clearances, checked here because the channel has to
// miss the kickstand boss, the keyboard hinge, and the spine bar.
kbd_cable_ok    = kbd_cable_z0 >= wall_t + 0.6
                  && kbd_cable_z0 < ledge_h - 8.0
                  && kbd_cable_y[0] >= wall_t - 0.01
                  && (ledge_y1 - kbd_cable_y[1]) >= wall_t - 0.01;
kbd_cable_clears_ks = (abs(cable_x) - kbd_cable_w/2)
                      > (ks_track_x + ks_track_w/2 + ks_boss_cheek);
kbd_cable_clears_hinge = (abs(cable_x) + kbd_cable_w/2)
                         < (kbd_hinge_x_out - kbd_hinge_span_axis - clr_slip);
kbd_cable_clears_spine = (abs(cable_x) - kbd_cable_w/2) > spine_span/2;

// Front cover, split off-centre so its seam never lines up with the body's.
// It screws into a flange running right round the front opening, which is why
// the pack chamber is inset further than the board chamber.
cover_flange    = 8.0;
cover_seam_x    = 40.0;
cover_screw     = 3.0;
cover_insert_od = 4.2;
cover_insert_len = 5.0;
cover_z0        = ledge_h + clr_snug;            // sits on top of the ledge
cover_z1        = body_h - wall_t - clr_snug;
cover_x         = board_cav_x - clr_snug;

// Pack chamber: inset by the flange on every side, and stopped short top and
// bottom so there is solid material to take the cover screws.
pack_cav_x      = board_cav_x - cover_flange;         // 121.00
pack_cav_z      = [cover_z0 + cover_flange, body_h - wall_t - cover_flange];
pack_cav_ok     = bat_z0 >= pack_cav_z[0] && bat_z1 <= pack_cav_z[1]
                  && pack_cav_x >= bat_size[0]/2 + clr_slip;
bat_ear_fits    = bat_ear_z_min > pack_cav_z[0] + 1.0;

cover_screw_xz  = concat(
    [for (z = [23.5, 68, 114]) [-(pack_cav_x + cover_flange/2), z]],
    [for (z = [39.0, 95.0, 135.5]) [ (pack_cav_x + cover_flange/2), z]],
    [for (x = [-100, -25, 25, 55, 100], s = [-1, 1])
        [x, (s < 0) ? cover_z0 + cover_flange/2 : cover_z1 - cover_flange/2]]);
cover_screws_clear_seam = min([for (p = cover_screw_xz) abs(p[0] - cover_seam_x)]) > cover_screw + 4.0;
cover_screws_clear_knuckle = max([for (p = cover_screw_xz) if (p[1] > 150) abs(p[0])]) < scr_knuckle_x[0] - cover_screw;
cover_screws_clear_wifi = min([
    for (p = cover_screw_xz) if (p[0] < wifi_pocket_x[1])
        (p[1] < wifi_pocket_z[0]) ? wifi_pocket_z[0] - p[1] :
        (p[1] > wifi_pocket_z[1]) ? p[1] - wifi_pocket_z[1] : -1
]) > cover_insert_od/2 + 2.0;

// Left (+X) board_cav inner rail thinned 5 mm outboard (129.0 -> 134.0) below
// the display hinge to give the screen's right-angle USB-C cable room, plus
// front-open rounded USB-C pockets trimmed 7 mm shallower (144.0 -> 137.0)
// since both internal plugs are right-angled.
left_rail_thin_x  = [board_cav_x - 2.0, board_cav_x + 5.0]; // [127.0, 134.0] (20.55 mm past PCB)
left_rail_thin_z  = [wall_t, scr_flange_z[0] - 1.0];       // below display hinge bracket relief
left_bay_pocket_x = [pack_cav_x - 3.5, 137.0];             // 23.55 mm past PCB (7 mm shallower)
left_bay_pocket_z = [[bay_z[0] - 17.41, bay_z[0] + 12.59],
                     [bay_z[1] - 13.01, bay_z[1] + 13.99]]; // lower (kbd) & upper (disp) USB-C pockets
left_bay_pocket_r = 2.5;
left_bay_depth    = left_bay_pocket_x[1] - mb_size[0]/2; // 23.55 mm clear past connector
left_bay_ok       = left_bay_pocket_x[1] <= shell_w/2 - 10.0
                    && left_rail_thin_x[1] <= left_bay_pocket_x[1]
                    && left_bay_pocket_z[1][1] < scr_flange_z[0] - 5.0
                    && left_bay_pocket_z[0][0] <= bay_z[0] - bay_span/2 - 5.0
                    && left_bay_pocket_z[0][1] >= bay_z[0] + bay_span/2 + 5.0
                    && left_bay_pocket_z[1][0] <= bay_z[1] - bay_span/2 - 5.0
                    && left_bay_pocket_z[1][1] >= bay_z[1] + bay_span/2 + 5.0;

// Flush rebated overlap flanges on the front cover sealing the two left (+X)
// USB-C bay pockets (one continuous flange spanning both bays and bearing on
// the 15 mm inter-bay bridge) and the right (-X) M.2/WiFi pocket.
cover_bay_lip       = 3.0;                                 // solid rebate shelf width past pocket edges
cover_bay_clr       = 0.20;                                // per-edge fit clearance into body rebate
cover_bay_r         = 2.5;                                 // flange outer corner radius (rebate = +clr)
cover_left_flange_x = [cover_x - 10.0,
                       left_bay_pocket_x[1] + cover_bay_lip]; // [118.90, 140.00]
cover_left_flange_z = [left_bay_pocket_z[0][0] - cover_bay_lip,
                       left_bay_pocket_z[1][1] + cover_bay_lip]; // [53.00, 131.00]
cover_wifi_flange_x = [wifi_pocket_x[0] - cover_bay_lip,
                       -cover_x + 10.0];                   // [-149.65, -118.90]
cover_wifi_flange_z = [wifi_pocket_z[0] - cover_bay_lip,
                       wifi_pocket_z[1] + cover_bay_lip];  // [26.13, 58.63]
cover_flanges_ok    = (cover_left_flange_x[1] + cover_bay_clr) <= shell_w/2 - 10.0
                      && (cover_left_flange_z[1] + cover_bay_clr) < scr_flange_z[0] - 5.0
                      && (cover_left_flange_z[0] - cover_bay_clr) > cover_z0 + cover_flange
                      && -(cover_wifi_flange_x[0] - cover_bay_clr) <= shell_w/2 - 5.0
                      && (cover_wifi_flange_z[0] - cover_bay_clr) > ledge_h + 10.0
                      && (body_t - cover_t) - bay_well_outer_y1 >= 2.4;

// Front-loaded divider bolted onto integral stop pads in board_cav.
// Sized to drop straight through pack_cav after both halves are joined and
// the mainboard is installed (avoiding a ship-in-a-bottle perimeter slot).
div_w           = 2*pack_cav_x - 2*clr_slip;          // 241.20
div_h           = pack_cav_z[1] - pack_cav_z[0] - 2*clr_slip; // 132.90
div_z0          = pack_cav_z[0] + clr_slip;           // 22.05
div_fits_bed    = div_w <= bed[0] && div_h <= bed[1];
div_clears_pack = div_w/2 >= bat_size[0]/2 + clr_slip;

// Four bolted stop pads (2 bottom, 2 top) + 1 centre-top support pad
div_pad_bot_x   = [[-65, -35], [35, 65]];
div_pad_bot_z   = [pack_cav_z[0], 28.5];
div_pad_top_x   = [[-115, -90], [98, 115]];
div_pad_top_z   = [body_h - 26.75, body_h - 18.75];   // [142.0, 150.0]
div_pad_mid_x   = [-14, 14];                          // widened +/-12 -> +/-14 for 3.0 mm end walls past +/-11 dowel bore
div_screw_xz    = [[-50, 25.0], [50, 25.0],
                   [-102, (div_pad_top_z[0] + div_pad_top_z[1])/2],
                   [ 106, (div_pad_top_z[0] + div_pad_top_z[1])/2]];
div_screw       = cover_screw;                        // M3 countersunk
div_insert_od   = cover_insert_od;                    // 4.2
div_insert_len  = cover_insert_len;                   // 5.0

// Open bottom-left corner notch in divider for battery cable (opens to +X and -Z
// edges like disp_div_notch so divider can be removed without unplugging battery).
div_bat_slot_x  = [67.0, pack_cav_x + 1.0];           // [67.0, 122.0] clears stop pad (<=65) & BATTERY CONN (79.25..102.95)
div_bat_slot_z  = [pack_cav_z[0] - 1.0, bat_conn_cz[1] + 1.34]; // [20.65, 42.50] clears BATTERY CONN top (41.16)
div_bat_notch_r = 3.0;                                // concave inner corner fillet at (67.0, 42.50)

// Battery retention cradle rails on front (+y) face of divider
bat_cradle_h    = 5.5;                                // y_bat0 .. y_bat0+5.5 (below swollen 7.25)
bat_cradle_t    = 3.0;                                // rail thickness in Z
bat_cradle_x    = 114.0;
bat_tab_notch_clr = 2.0;                              // per-side clearance past R1.5 root (absorbs +/-1.0 pack X play)
bat_tab_notch_w   = bat_tab_w + 2*bat_tab_root_r + 2*bat_tab_notch_clr; // 22.0 (+/-11.0 -> 3.5/side to 15 mm tab)
bat_cradle_hi_segs = [
    [-bat_cradle_x,                     bat_tab_cx[0] - bat_tab_notch_w/2],
    [bat_tab_cx[0] + bat_tab_notch_w/2, bat_tab_cx[1] - bat_tab_notch_w/2],
    [bat_tab_cx[1] + bat_tab_notch_w/2, bat_tab_cx[2] - bat_tab_notch_w/2],
    [bat_tab_cx[2] + bat_tab_notch_w/2, bat_tab_cx[3] - bat_tab_notch_w/2],
    [bat_tab_cx[3] + bat_tab_notch_w/2, bat_cradle_x]
];
bat_cradle_lo_segs = [[-bat_cradle_x, -16.0], [6.0, 51.0]]; // clears centre ear (x=-5) & cable (STEP bundle from x=54.35, slot x>=67)
bat_cradle_hi_z = [bat_z1 + clr_slip, bat_z1 + clr_slip + bat_cradle_t];
bat_cradle_lo_z = [bat_z0 - clr_slip - bat_cradle_t, bat_z0 - clr_slip];
bat_tabs_fit    = bat_tab_z_max < pack_cav_z[1] - 1.0
                  && min([for (s = bat_cradle_hi_segs) s[1] - s[0]]) >= 10.0;
div_clears_mb   = div_pad_bot_z[1] < mb_z0 - 1.0 && div_pad_top_z[0] > mb_z1 + 1.0;
div_bat_notch_ok = div_bat_slot_x[0] >= div_pad_bot_x[1][1] + 2.0
                   && div_bat_slot_x[0] <= bat_conn_cx[0] - 8.0
                   && div_bat_slot_z[1] >= bat_conn_cz[1] + 1.0
                   && div_bat_slot_x[0] > bat_cradle_lo_segs[1][1] + 10.0
                   && bat_cradle_lo_z[0] > div_screw_xz[0][1] + div_screw + 3.0;

// Emergency onboard power switch access pinhole (coaxial through cover_right
// and divider, with a funnel-mouthed guide boss on divider's +Y face matching
// bat_cradle_h so a paperclip / SIM tool / 2 mm hex key hits the Ø0.85 actuator).
emerg_pwr_d       = 2.60;                // bore ID (passes paperclip, SIM pin, 2 mm hex)
emerg_pwr_cov_ch  = 0.60;                // 45-deg front lead-in chamfer on cover_right
emerg_pwr_boss_od = 6.60;                // 2.0 mm radial wall around Ø2.60 bore on divider
emerg_pwr_boss_h  = bat_cradle_h;        // 5.50 (matches cradle rail height; 2.15 clear of cover)
emerg_pwr_funnel  = 1.00;                // 45-deg self-centering entry funnel (Ø2.6 -> Ø4.6)
emerg_pwr_ok      = emerg_pwr_cx < cover_seam_x - 10.0
                    && emerg_pwr_cx > -pack_cav_x + emerg_pwr_boss_od/2 + 5.0
                    && emerg_pwr_cz - emerg_pwr_boss_od/2 > bat_tab_z_max + 3.0
                    && emerg_pwr_cz - emerg_pwr_boss_od/2 > bat_cradle_hi_z[1] + 5.0
                    && emerg_pwr_cz + emerg_pwr_boss_od/2 < div_pad_top_z[0] - 3.0
                    && y_bat0 + emerg_pwr_boss_h < body_t - cover_t - 1.5
                    && min([for (p = div_screw_xz) norm([p[0] - emerg_pwr_cx, p[1] - emerg_pwr_cz])])
                       > emerg_pwr_boss_od/2 + div_screw + 3.0
                    && min([for (p = cover_screw_xz) norm([p[0] - emerg_pwr_cx, p[1] - emerg_pwr_cz])])
                       > emerg_pwr_d/2 + cover_screw + 5.0;

// Top centreline alignment dowel pins (x = 0, reusing the BOM's Ø3.0 x 20 mm
// steel dowels, Ø3.20 x 22.0 mm blind bores -> 11.0 mm per half):
//   [0] top cover-flange rail above pack_cav_z[1] (y 16.15..25.80, z 155.35..165.75)
//   [1] centre-top divider stop block div_pad_mid (y 0..16.15, z 139.0..147.0)
body_dowel_d       = ks_rod_d + 0.20;                 // 3.20 bore for Ø3.0 steel pin (matches scr_dowel_d)
body_dowel_span    = 22.0;                            // x = -11..+11 (1.0 mm axial margin/side on 20 mm pin)
body_dowel_rail_yz = [(y_comp + (body_t - cover_t))/2,
                      (pack_cav_z[1] + body_h)/2];    // [20.975, 160.55] -> 3.225 Y walls, 3.60 Z walls
body_dowel_mid_yz  = [y_comp/2,
                      (div_pad_top_z[0] + div_pad_top_z[1])/2]; // [8.075, 143.00] -> 6.475 Y walls, 2.40 Z walls
body_dowel_yz      = [body_dowel_rail_yz, body_dowel_mid_yz];
body_dowel_ok      = (body_dowel_rail_yz[0] - body_dowel_d/2 - y_comp) >= wall_t
                     && ((body_t - cover_t) - (body_dowel_rail_yz[0] + body_dowel_d/2)) >= wall_t
                     && (body_dowel_rail_yz[1] - body_dowel_d/2 - pack_cav_z[1]) >= wall_t
                     && (body_h - (body_dowel_rail_yz[1] + body_dowel_d/2)) >= wall_t
                     && (body_dowel_mid_yz[0] - body_dowel_d/2) >= wall_t
                     && (y_comp - (body_dowel_mid_yz[0] + body_dowel_d/2)) >= wall_t
                     && (body_dowel_mid_yz[1] - body_dowel_d/2 - div_pad_top_z[0]) >= wall_t - 0.01
                     && (div_pad_top_z[1] - (body_dowel_mid_yz[1] + body_dowel_d/2)) >= wall_t - 0.01
                     && (-div_pad_mid_x[0] - body_dowel_span/2) >= 2.5
                     && ( div_pad_mid_x[1] - body_dowel_span/2) >= 2.5
                     && div_pad_mid_x[1] <= duct_x_lo[0] - 5.0
                     && div_pad_top_z[0] > vent_rear_z[1] + 2.0
                     && min([for (p = cover_screw_xz) if (p[1] > 150) abs(p[0])])
                        - cover_insert_od/2 - body_dowel_span/2 >= 5.0;

// Top-right recessed power button (body_right, z = body_h, pressing -Z).
// Sized for a 6.0 x 6.0 x 5.0 mm momentary tactile microswitch (5.0 mm height
// includes actuator; two leads oriented fore-and-aft along Y extend down along
// -Z). Aligned in Y with the top exhaust vents (y = 9.25), loaded from the
// front (+Y) above pack_cav_z[1] onto a solid printed backstop with a 3.00 mm
// continuous central lead slot into board_cav, and locked behind cover_right
// by a stepped retainer plug (zero overhangs, zero glue, zero divider/cover edits).
pwr_x              = -65.0;                       // clear of cover screws (-100, -25) & div pads (-90, -12)
pwr_y              = 9.25;                        // aligned with top exhaust vents (6.5 & 12.0)
pwr_sw_w           = 6.0;                         // [SPEC] measured microswitch body X/Y width
pwr_sw_h           = 5.0;                         // [SPEC] measured total height incl. actuator
pwr_sw_clr         = 0.20;                        // per-side slip clearance
pwr_pkt_w          = pwr_sw_w + 2*pwr_sw_clr;     // 6.40 switch pocket width/depth (y = 6.05..12.45)
pwr_cap_d          = 6.0;                         // printed cap stem OD
pwr_bore_d         = pwr_cap_d + 0.50;            // 6.50 top bore (0.25/side slip)
pwr_chamf          = 1.0;                         // 45 deg top finger dish (Ø8.50 at z = body_h)
pwr_cap_recess     = 0.70;                        // cap top sub-flush below body_h
pwr_cap_brim_d     = 7.8;                         // retaining brim OD (cannot exit Ø6.50 top bore)
pwr_cap_brim_h     = 1.20;                        // brim thickness (thinned from 1.40 -> +0.20 switch headroom)
pwr_cap_brim_gap   = 0.25;                        // resting gap below top wall (absorbs +0.25 switch tol)
pwr_sw_z_clr       = 0.20;                        // extra Z clearance between switch slot floor and cap brim
pwr_cap_top_z      = body_h - pwr_cap_recess;     // 165.05
pwr_cap_brim_z1    = body_h - wall_t - pwr_cap_brim_gap; // 163.10
pwr_cap_brim_z0    = pwr_cap_brim_z1 - pwr_cap_brim_h;   // 161.90
pwr_cap_h          = pwr_cap_top_z - pwr_cap_brim_z0;    // 3.15 total printed cap height (1.20 brim + 1.95 stem)
pwr_sw_z0          = pwr_cap_brim_z0 - pwr_sw_h - pwr_sw_z_clr; // 156.70 solid backstop top face (+1.35 above pack_cav_z[1])
pwr_backstop_t     = wall_t;                      // 2.40 solid backstop thickness
pwr_backstop_z0    = pwr_sw_z0 - pwr_backstop_t;  // 154.30 (19.01 mm above mb_z1)
pwr_lead_w         = 3.00;                        // continuous central lead slot (1.50 mm shelf/side under 6.0 switch)
pwr_lead_y0        = pwr_y - pwr_pkt_w/2 - 0.40;  // 5.65 extra rear clearance for edge/crimped Y-aligned leads
pwr_chan_w         = pwr_cap_brim_d + 0.60;       // 8.40 upper channel & brim pocket width
pwr_cradle_w       = pwr_chan_w + 2*2.30;         // 13.00 cradle outer width (2.30 walls)
pwr_cap_load_clr   = 1.20;                        // vertical slip clearance when sliding cap in horizontally
pwr_brim_floor_z   = (body_h - wall_t) - pwr_cap_h - pwr_cap_load_clr; // 159.00 (4.35 chan vs 3.15 cap; 2.30 switch walls)
pwr_ret_clr        = 0.20;                        // front face clearance behind cover_right (y depth)
pwr_ret_fit_clr    = clr_snug;                    // 0.10 per-side X/Z body fit clearance (was 0.20 -> loose)
pwr_ret_w          = pwr_chan_w - 2*pwr_ret_fit_clr; // 8.20 retainer body width (2.60/side on 156.70 ledges)
pwr_ret_y0_lo      = pwr_y + pwr_pkt_w/2 + 0.10;  // 12.55 lower nose traps 6.0 switch (y=6.05..12.45)
pwr_ret_y0_hi      = pwr_y + pwr_cap_brim_d/2 + 0.40; // 13.55 upper step clears Ø7.8 cap brim (y<=13.15)
pwr_ret_y1         = body_t - cover_t - pwr_ret_clr;  // 25.60 clears cover_right (25.80)
pwr_ret_z0         = pwr_sw_z0 + pwr_ret_fit_clr; // 156.80 clears 156.70 ledges & divider (154.95)
pwr_ret_z_mid      = pwr_cap_brim_z0 - 1.10;      // 160.80 (1.10 below resting cap brim, 0.90 below 5.0 switch)
pwr_ret_z1         = body_h - wall_t - pwr_ret_fit_clr; // 163.25 clears top wall underside (163.35)
pwr_ret_rib_h      = pwr_ret_fit_clr + 0.02;      // 0.12 side rib height -> 8.44 crest (+0.02/side crush in 8.40 slot)
pwr_ret_rib_w      = 1.20;                        // rib base width in Z
pwr_ret_rib_flat   = 0.40;                        // rib flat crest width in Z (1 nozzle width)
pwr_ret_rib_y0     = pwr_ret_y0_hi + 0.95;        // 14.50 starts back of upper step for self-aligning entry
pwr_ret_rib_y1     = pwr_ret_y1 - 0.20;           // 25.40 stops 0.20 above bed face (avoids elephant's foot)
pwr_ret_rib_lead   = 2.50;                        // 2.7 deg lead-in ramp (14.50..17.00, zero overhang)
pwr_ret_rib_tail   = 1.00;                        // 6.8 deg front taper (24.40..25.40, zero overhang; 7.40 grip)
pwr_ret_rib_zs     = [pwr_ret_z0 + 1.50, pwr_ret_z1 - 1.20]; // [158.30, 162.05] one pair per step
pwr_ret_pull_w     = 4.00;                        // top-front extraction hook pocket width (2.10 solid cheeks/side)
pwr_ret_pull_mouth = 1.40;                        // entry mouth height below z1 (1.50 clear to ceiling)
pwr_ret_pull_lip   = 1.20;                        // front catch lip thickness in Y (6 print layers)
pwr_ret_pull_hook  = 1.20;                        // vertical -Y catch face depth behind lip
pwr_ret_pull_gap   = 1.60;                        // pocket floor length in Y behind lip for driver/tweezers tip
pwr_btn_ok         = pwr_x - pwr_cradle_w/2 > div_pad_top_x[0][1] + 5.0
                     && pwr_x + pwr_cradle_w/2 < div_pad_mid_x[0] - 5.0
                     && pwr_x - pwr_cradle_w/2 > -scr_knuckle_x[0] + 5.0
                     && min([for (p = cover_screw_xz) if (p[1] > 150) abs(p[0] - pwr_x)]) > pwr_cradle_w/2 + cover_insert_od/2 + 5.0
                     && pwr_y - (pwr_bore_d/2 + pwr_chamf) >= 4.0
                     && pwr_y + (pwr_bore_d/2 + pwr_chamf) <= body_t - 4.0
                     && pwr_backstop_z0 > mb_z1 + 15.0
                     && pwr_ret_z0 > div_z0 + div_h + 0.5
                     && pwr_cap_top_z <= body_h - 0.5
                     && pwr_cap_brim_d > pwr_bore_d + 1.0
                     && pwr_sw_z0 >= pack_cav_z[1] + 1.2
                     && (pwr_sw_w - pwr_lead_w)/2 >= 1.2
                     && (pwr_ret_w - pwr_lead_w)/2 >= 2.0
                     && pwr_ret_w < pwr_chan_w - 0.15
                     && pwr_ret_w + 2*pwr_ret_rib_h <= pwr_chan_w + 0.08
                     && pwr_ret_rib_y0 > pwr_ret_y0_hi + 0.5
                     && pwr_ret_rib_y1 < pwr_ret_y1
                     && (pwr_ret_rib_y1 - pwr_ret_rib_y0) > (pwr_ret_rib_lead + pwr_ret_rib_tail + 2.0)
                     && pwr_ret_rib_zs[0] - pwr_ret_rib_w/2 >= pwr_ret_z0 + 0.5
                     && pwr_ret_rib_zs[0] + pwr_ret_rib_w/2 <= pwr_ret_z_mid - 0.5
                     && pwr_ret_rib_zs[1] - pwr_ret_rib_w/2 >= pwr_ret_z_mid + 0.4
                     && pwr_ret_rib_zs[1] + pwr_ret_rib_w/2 <= pwr_ret_z1 - 0.4
                     && (pwr_ret_w - pwr_ret_pull_w)/2 >= 2.0
                     && pwr_ret_z1 - (pwr_ret_pull_mouth + pwr_ret_pull_hook) >= pwr_ret_z0 + 3.0
                     && pwr_ret_y1 - pwr_ret_pull_lip - pwr_ret_pull_gap
                        - (pwr_ret_pull_mouth + pwr_ret_pull_hook) >= pwr_ret_y0_hi + 4.0
                     && (body_h - wall_t) - pwr_brim_floor_z >= pwr_cap_h + 0.99
                     && pwr_brim_floor_z - pwr_sw_z0 >= 2.2
                     && pwr_ret_z_mid <= pwr_cap_brim_z0 - 0.8;

// ---------------------------------------------------------------------------
// Screen housing & Option A display USB-C cable crossing
//
// Two-half slide-together clamshell (screen_left + screen_right at x = 0),
// captured around the 308 x 132 x 12.15 panel slab, clamped from the rear
// through the panel's 4x M4 bosses so the front bezel lip never loads the
// flush glass, and aligned across x = 0 by 2x Ø3.0 steel dowels below the
// bump plus a hidden Y-step lap in the top bezel beam.
//
// Hinges: LCD_BRK + SUP_BRK from Framework's 13.5 hinge STEP/drawing are
// mirror-symmetric L/R (no joggle on the screen side), carrying 3x Ø3.30
// holes per side in the 11.34 mm void outboard of the bump. Stepping the
// rear bump-depth section down at z = 155.0 gives full 125 deg service swing.
// ---------------------------------------------------------------------------
scr_panel_clr   = 0.30;                               // per-side XY panel slip -> 2.10 mm walls
scr_panel_y_clr = 0.15;                               // axial relief behind front lip (avoids stressing glass)
scr_panel_w     = lcd_module[0] + 2*scr_panel_clr;    // 308.60
scr_panel_h     = lcd_module[1] + 2*scr_panel_clr;    // 132.60
scr_panel_r     = 4.0;                                // <= lcd_corner_r (4.5), uniform ~2.1 mm corner wall
scr_aperture_r  = 2.0;

y_scr_rear_in   = y_scr0 + wall_t;                    // 32.20, inner face supporting bump back
y_scr_panel0    = y_scr_rear_in + lcd_bump[2];        // 43.54, panel slab rear face
y_scr_glass     = y_scr_panel0 + lcd_module[2];       // 55.69, panel front glass
y_scr_lip0      = y_scr_glass + scr_panel_y_clr;      // 55.84 -> 1.35 mm front bezel lip
scr_panel_z0    = scr_rise + wall_t;                  // 31.35
scr_panel_z1    = scr_panel_z0 + lcd_module[1];       // 163.35
scr_bump_z0     = scr_panel_z0 + lcd_bump_y0;         // 47.225
scr_bump_z1     = scr_bump_z0 + lcd_bump[1];          // 147.475

// 4x M4 rear mount screws (75 x 60 mm pattern centred on the bump)
scr_m4_xs       = [-lcd_mnt_span[0]/2, lcd_mnt_span[0]/2];
scr_m4_zs       = [scr_bump_z0 + lcd_mnt_inset_y,
                   scr_bump_z0 + lcd_mnt_inset_y + lcd_mnt_span[1]];
scr_m4_bore_d   = lcd_mnt_screw + clr_slip;           // 4.4
scr_m4_csk_d    = 8.4;                                // 90 deg CSK flush at y_scr0
scr_m4_csk_h    = 2.0;                                // 0.40 mm cylindrical land in 2.40 mm wall
scr_m4_screw_len = 6.0;                               // M4 x 6 CSK -> 3.60 mm engagement in 5.0 mm hole
scr_m4_engage_ok = (scr_m4_screw_len - wall_t) >= 3.0
                   && (scr_m4_screw_len - wall_t) <= lcd_mnt_depth - 1.0;

// Upper-rear swing-clearance step, sloped shoulder risers, & open bump-top pocket (OSD, speakers, 3.5 mm jack)
scr_rear_top_z       = body_h - 10.75;                // 158.0, clears body corner to 125 deg service swing
scr_shoulder_ramp_y0 = 36.40;                         // shoulder bevel start in Y (clears 0..125 deg body top-face sweep)
scr_bump_open_x      = lcd_bump[0]/2 + 1.25;          // 66.50 -> 133.0 mm wide open pocket
scr_bump_open_z      = scr_bump_z1 - 0.475;           // 150.00, full top face of bump exposed
scr_bump_cheek_w     = wall_t;                        // 2.40 cheeks framing bump-top opening

// Screen-side hinge mounts [FW-STP] 13_5_hinge_l_assy.stp / 13_5_hinge_R_assy.stp
hinge_fw_x_off  = scr_hinge_x_out - 142.20;           // 12.00
hinge_fw_y_off  = scr_hinge_y + 4.00;                 // 33.80
hinge_fw_z_off  = scr_hinge_z + 4.25;                 // 165.925
hinge_lcd_holes_fw = [[118.45, 2.00, 10.10],          // Hole #1 (inboard, Zone A)
                      [124.45, 2.00,  7.20],          // Hole #2 (top, Zone A)
                      [132.30, 2.50, 15.65]];         // Hole #3 (outboard, Zone B)
scr_hinge_holes = [for (h = hinge_lcd_holes_fw)
                   [h[0] + hinge_fw_x_off, hinge_fw_y_off + h[1], hinge_fw_z_off - h[2]]];
scr_hinge_land_a_y   = hinge_fw_y_off + 2.00;         // 35.80 (Zone A)
scr_hinge_land_b_y   = hinge_fw_y_off + 2.50;         // 36.30 (Zone B, +0.50 step)
scr_hinge_insert_od  = cover_insert_od;               // 4.2, M3 heat-set
scr_hinge_insert_len = cover_insert_len;              // 5.0
scr_hinge_bore_d     = 5.2;                           // 0.80 / 1.30 mm rear skin on Zones A / B
scr_hinge_skin_ok    = (min(scr_hinge_land_a_y, scr_hinge_land_b_y) - scr_hinge_bore_d)
                       >= y_scr0 + 0.7;

// Stepped boss pads & barrel/shaft sweep reliefs (traced from STEP 0..125 deg)
scr_boss_a_x    = [125.0, 140.5];
scr_boss_a_z    = [body_h - 15.25, body_h - 6.45];
scr_boss_a_lo_x = [125.0, 135.5];
scr_boss_a_lo_z = [body_h - 18.25, body_h - 15.15];
scr_boss_b_x    = [140.5, scr_outer_w/2 - wall_t + 0.6];
scr_boss_b_z    = [body_h - 23.25, body_h - 13.25];
scr_boss_b_in_x = [138.0, 140.6];
scr_boss_b_in_z = [body_h - 23.25, body_h - 16.25];

scr_brl_in_x    = [108.0, 133.7];
scr_brl_in_y1   = 32.80;
scr_brl_in_z0   = body_h - 9.95;
scr_brl_lcd_x   = [108.0, 132.5];
scr_brl_lcd_y1  = 35.40;
scr_brl_lcd_z0  = body_h - 7.55;
scr_brl_out_x   = [133.7, 154.6];
scr_brl_out_y1  = 32.80;
scr_brl_out_z0  = body_h - 7.55;

// Option A display USB-C cable crossing (LEFT +X side only, below left hinge barrel)
disp_pass_x       = [111.0, 120.5];                   // 9.5 mm open-top vertical notch in cover_left (z 141.5..scr_shaft_z0)
disp_pass_scr_x   = [110.5, 121.0];                   // 10.5 x 14.0 mm vertical slot in screen_left
disp_pass_z       = [body_h - 27.25, body_h - 13.25]; // keeps Ø5 cable 3.8 mm below barrel
disp_div_notch_x  = [111.0, pack_cav_x + 1.0];        // open top-left corner notch in divider (9.6 x 16.35 mm)
disp_div_notch_z  = [body_h - 25.75, pack_cav_z[1] + 1.0];
disp_pass_ok      = (disp_pass_z[1] - disp_pass_z[0]) >= 12.5
                    && (disp_pass_x[1] - disp_pass_x[0]) >= 7.0
                    && disp_pass_z[1] <= scr_brl_in_z0 - 3.0
                    && disp_pass_z[1] <= scr_rear_top_z - 2.4
                    && disp_pass_scr_x[1] < 124.9
                    && min([for (p = cover_screw_xz)
                            let (cx = max(disp_pass_x[0], min(p[0], disp_pass_x[1])),
                                 cz = max(disp_pass_z[0], min(p[1], scr_shaft_z0)))
                            norm([p[0] - cx, p[1] - cz])]) > cover_screw + 4.0
                    && disp_div_notch_z[0] > bat_cradle_hi_z[1] + 5.0
                    && min([for (p = div_screw_xz)
                            let (cx = max(disp_div_notch_x[0], min(p[0], disp_div_notch_x[1])),
                                 cz = max(disp_div_notch_z[0], min(p[1], disp_div_notch_z[1])))
                            norm([p[0] - cx, p[1] - cz])]) >= div_screw + 2.0;
cover_screws_clear_left = min([
    for (p = cover_screw_xz) if (p[0] > pack_cav_x)
        let(c_flip = p[1] - pack_cav_z[0],
            c_lo   = (p[1] < left_bay_pocket_z[0][0]) ? left_bay_pocket_z[0][0] - p[1] :
                     (p[1] > left_bay_pocket_z[0][1]) ? p[1] - left_bay_pocket_z[0][1] : -1,
            c_hi   = (p[1] < left_bay_pocket_z[1][0]) ? left_bay_pocket_z[1][0] - p[1] :
                     (p[1] > left_bay_pocket_z[1][1]) ? p[1] - left_bay_pocket_z[1][1] : -1,
            dw     = disp_pass_x[1] - disp_pass_x[0],
            cz     = max(disp_pass_z[0] + dw/2, min(p[1], scr_shaft_z0)),
            c_disp = norm([p[0] - (disp_pass_x[0] + dw/2), p[1] - cz]) - dw/2)
        min(c_flip, c_lo, c_hi, c_disp)
]) > cover_insert_od/2 + 2.0;

// Centreline seam joinery (x = 0): bottom steel dowel pins + hidden top bezel Y-lap
scr_seam_boss_hw = 14.0;
scr_seam_boss_y1 = 42.50;
scr_seam_boss_z  = [scr_panel_z0 - scr_panel_clr, scr_rise + 16.55]; // below bump bottom
scr_dowel_d      = ks_rod_d + 0.20;                   // 3.20 bore for Ø3.0 steel pin
scr_dowel_span   = 22.0;                              // x = -11..+11
scr_dowel_y      = 37.5;
scr_dowel_zs     = [scr_rise + 6.55, scr_rise + 13.05];
scr_top_lap_x    = 4.0;
scr_top_lap_y1   = 48.50;

// Bottom-rear finger pull notches (|x| = [100, 136], right below each hinge).
// Enclosed behind a solid wall_t pull face so fingertips never touch or load
// the LCD panel, keeping the front bezel unbroken and both centre dowels intact.
scr_notch_x      = [100.0, 136.0];                    // 36.0 mm wide per side
scr_notch_h      = 8.0;                               // upward pull depth (z = 28.95..36.95)
scr_notch_r      = 4.0;                               // rounded top corners in XZ
scr_notch_y1     = y_scr_panel0 - wall_t;             // 41.14 -> 2.40 mm solid pull wall backing panel
scr_notch_lip_r  = 2.5;                               // convex fillet on bottom-front pull edge (min 2.09 mm wall to panel)
scr_notch_ok     = scr_notch_x[0] - wall_t > scr_seam_boss_hw + 2.0
                   && scr_notch_x[1] + wall_t < scr_panel_w/2 - scr_panel_r - 2.0
                   && scr_rise + scr_notch_h + wall_t < scr_bump_z0 - 2.0
                   && scr_notch_y1 > y_scr_rear_in + 6.0
                   && scr_notch_lip_r <= scr_notch_h - scr_notch_r;

// Rear clearance pockets in screen_left / screen_right for the 4x M2.5 BASE_BRK
// screw heads on body_left / body_right when closed (3.00 mm past leaf front
// face y=28.60 -> clears pan, button, and 2.5 mm SHCS heads across 0..125 deg
// swing; enclosed inside scr_rear_cav by a wall_t housing).
scr_m25_head_clr = 3.00;                                  // clearance past BASE_BRK front face (28.60)
scr_m25_pkt_y1   = max(scr_land_y_l, scr_land_y_r) + hinge_flange_t + scr_m25_head_clr; // 31.60 (1.80 deep into y_scr0)
scr_m25_pkt_x    = [hinge_row_x0 - 3.50, scr_flange_x[1]]; // [128.50, 154.60] (26.10 wide)
scr_m25_pkt_z    = [scr_land_z - 3.625, scr_land_z + 2.975]; // [136.50, 143.10] (6.60 tall; clears swing dip below)
scr_m25_pkt_r    = 2.0;                                   // XZ corner fillet radius
scr_m25_pkt_ok   = scr_m25_pkt_y1 - (max(scr_land_y_l, scr_land_y_r) + hinge_flange_t) >= 2.99
                   && scr_m25_pkt_y1 + wall_t < scr_hinge_land_a_y - 0.5
                   && scr_m25_pkt_y1 + wall_t < y_scr_panel0 - 5.0
                   && scr_m25_pkt_x[0] - wall_t > disp_pass_scr_x[1] + 4.0
                   && scr_m25_pkt_x[1] <= scr_outer_w/2 - 1.5
                   && scr_m25_pkt_z[1] <= scr_hinge_holes[2][2] - scr_hinge_insert_od/2 - 2.0;

stagger_seams   = true;

body_piece_w    = body_outer_w/split_n;
scr_piece_w     = scr_outer_w/split_n;
cover_piece_w   = [-cover_wifi_flange_x[0] + cover_seam_x,
                   cover_left_flange_x[1] - cover_seam_x];

// Does a part fit the bed, allowing free rotation about Z? A W x D rectangle
// fits a square of side S at angle t when both rotated bounding-box extents
// are within S; for a square bed the best angle is 45 deg.
function fits_bed(w, d) =
    let (s = min(bed[0], bed[1]),
         k = (w + d) * 0.70710678)      // extent at 45 deg, both axes equal
    (w <= bed[0] && d <= bed[1]) || (w <= bed[1] && d <= bed[0]) || (k <= s);

// ---------------------------------------------------------------------------
// Hinge holding-torque check
//
// The panel no longer flips, so the hinge's job changed. Two cases:
//
//   WORKING   the panel hangs. Its centroid is scr_outer_t/2 forward of the
//             axis, so there is a small moment trying to swing it open, and
//             that is all. Nothing has to be held up.
//   SERVICE   swinging it clear sweeps through horizontal, which is the worst
//             case and the number the hinge is sized on.
//
// The arm shrank, because the axis is now a knuckle-radius below the panel's
// top edge rather than at its bottom: the centroid sits 61.3 mm below the axis
// and 13.7 forward of it.
scr_arm_down    = scr_outer_h/2 - hinge_envelope_t/2;    // 61.33 mm
scr_arm_fwd     = scr_outer_t/2;                         // 13.70 mm
scr_com_arm     = sqrt(scr_arm_down*scr_arm_down + scr_arm_fwd*scr_arm_fwd)/1000;

KGFCM_TO_NM     = 0.0980665;             // 1 kgf.cm in N.m
hinge_hold_Nm   = 2 * hinge_torque_open * KGFCM_TO_NM;   // two hinges
scr_moment_Nm   = scr_mass * 9.81 * scr_com_arm;
hinge_margin    = hinge_hold_Nm / scr_moment_Nm;
scr_mass_limit  = hinge_hold_Nm / (9.81 * scr_com_arm);

// Moment in the working position: the panel simply hangs, and only its
// centroid's forward offset counts. The hinge holds this with a wide margin,
// so the panel does not need a latch to stay shut against gravity - though a
// magnet or catch is still wanted so it cannot swing open in a bag.
scr_moment_rest_Nm = scr_mass * 9.81 * scr_arm_fwd/1000;
scr_rest_margin    = hinge_hold_Nm / scr_moment_rest_Nm;

// Keyboard hinge, same calculation on the other leaf.
kbd_com_arm     = kbd_tray_h/2/1000;
kbd_hold_Nm     = 2 * kbd_hinge_Nm;          // TAODAN pair
kbd_moment_Nm   = mass_kbd_total * 9.81 * kbd_com_arm;
kbd_margin      = kbd_hold_Nm / kbd_moment_Nm;

// ---------------------------------------------------------------------------
// Does the lower tray spine slot stay clear of the keyboard pocket and of
// the cable trough that now runs behind it?
tray_spine_lo_clear = tray_spine_lo_z[1] + spine_clr < kbd_z0
                      && tray_spine_lo_y[1] + spine_clr < kbd_trough_y[0];
kbd_plug_pocket_x  = [-16.0, 36.0];                     // open-top USB-C plug bay (+20 mm on left/+x side)
kbd_trough_open_z0 = tray_spine_lo_z[1] + spine_clr + 1.0; // lateral channel clears lower spine bar
kbd_trough_x_hi    = kbd_pass_x[1];                     // left side only; right side stays solid

echo(str("== v2 vertical =="));
echo(str("Body  ", body_outer_w, " x ", body_t, " (deep) x ", body_h,
         " high; ledge ", ledge_h, " + panel ", scr_outer_h,
         ", board fits=", body_h_ok));
echo(str("Folded stack ", body_outer_w, " x ", body_h, " x ", closed_t,
         " mm  = ", body_outer_w*body_h*closed_t/1e6, " L envelope"));
echo(str("Y stack: wall ", y_rear_wall, " | plenum ", plenum_t, " | board ",
         mb_thick, " | divider ", bat_divider_t, " | pack ", bat_t_swollen,
         " | cover ", cover_t, "  -> ", body_t));
echo(str("Board z ", mb_z0, "..", mb_z1, "; pack z ", bat_z0, "..", bat_z1,
         "; board left uncovered above pack ", bat_over_fan_clear, " mm"));
echo(str("Exhaust plenum above board ", plenum_top_h,
         " mm; intake plenum behind board ", plenum_t, " mm"));
echo(str("Fan ", fan_h_top, " + ", fan_h_bot, " = ", fan_h_sum, " vs stated ",
         fan_h, " -> sits in a board cut-out=", fan_in_cutout));
echo(str("Board envelope: pcb ", pcb_t, " [MEASURE] + top ", mb_clear_top,
         " = ", mb_thick, " forward, ", mb_clear_bot,
         " rearward (fan sets both, not the general field)"));
echo(str("Fan R", fan_r, " at board (", fan_centre[0], ",", fan_centre[1],
         ") -> case x ", fan_x_range, " z ", fan_z_range,
         "  [board +x maps to case -x]"));
echo(str("Exhaust: ", exh_slot_n, " x ", exh_slot_w, " slots, case x ", exh_cx,
         ", face at z ", exh_z, " (", exh_face_y - mb_y_max,
         " proud of the PCB edge), ", exh_clear_h, " mm of plenum above it"));
echo(str("Expansion bays at case z ", bay_z, ", ", bay_span,
         " tall, on both side rails"));
echo(str("Card ", card_size, " -> opening ", bay_open_z, " x ", bay_open_y,
         ", ", bay_depth, " deep. Reach needed ", bay_reach,
         " (neck ", bay_plug_neck, ") -> card sits ", bay_recess,
         " mm RECESSED; seats flush=", bay_card_seats));
echo(str("Display plugs into the ", disp_bay_side, " ", 
         (disp_bay_z == bay_z[1]) ? "upper" : "lower", " bay at case x ",
         disp_bay_x, " z ", disp_bay_z, "; exhaust is ", disp_bay_dx,
         " mm to the side and ", disp_bay_dz, " mm above it"));
echo(str("Keyboard plugs into the ", kbd_bay_side, " lower bay at case x ",
         kbd_bay_x, " z ", kbd_bay_z, "; cable trench x ", cable_x, " w=",
         kbd_cable_w, " z ", kbd_cable_z0, "..", ledge_h, " y ", kbd_cable_y,
         " (front sealed ", ledge_y1 - kbd_cable_y[1],
         "); clears floor+ledge=", kbd_cable_ok,
         " kickstand=", kbd_cable_clears_ks, " hinge=", kbd_cable_clears_hinge,
         " spine=", kbd_cable_clears_spine));
echo(str("Left bays front-open pockets x=", left_bay_pocket_x, " z=",
         left_bay_pocket_z, " (", left_bay_depth, " mm past connector, ",
         bay_cable_strip, " mm board_cav, rail_thin_x=", left_rail_thin_x[1],
         ", ok=", left_bay_ok, ")"));
echo(str("Right bays connected rear-open step (cut=", bay_cut_external,
         "): guide ", bay_guide_z, "x", bay_guide_y1 - bay_guide_y0,
         " y=[", bay_guide_y0, ",", bay_guide_y1,
         "] step_x=", bay_step_x, ", outer step z=[", bay_well_z0, ",",
         bay_well_z1, "] outer_lip_z=[", bay_well_outer_z0, ",",
         bay_well_outer_z1, "] outer_lip_y1=", bay_well_outer_y1,
         " y=[", bay_well_y0, ",", bay_well_y1,
         "] r=[", bay_well_r_in, ",", bay_well_r_out, ",", bay_well_r_y,
         "], recess=", bay_recess, ", guide_web_z=", bay_web_z,
         ", wifi_wall=", bay_well_wifi_wall,
         "; clears_div=", bay_clears_div, " clears_wifi=", bay_clears_wifi,
         " clears_hinge=", bay_clears_hinge, " walls_ok=", bay_walls_ok,
         " clears_pcb=", bay_clears_pcb, " rails_x=", bay_rail_x,
         " rails_ok=", bay_rails_ok, ", rear_open=", bay_rear_open,
         " rear_x0=", bay_rear_open_x0, " rear_ok=", bay_rear_open_ok,
         ", grip_z=", bay_rear_grip_z, " grip_x0=", bay_rear_grip_x0,
         " grip_boss_clr=", bay_rear_grip_boss_clr, " grip_ok=", bay_rear_grip_ok));
echo(str("  panel USB-C at case x ", lcd_usbc_cx, " z ", lcd_usbc_cz,
         " -> cable climbs ", disp_cable_rise, " mm and runs ",
         disp_cable_run, " mm across, of ", usbc_run_x,
         " mm available beside the bump"));
echo(str("Intake field x ", vent_rear_x, " z ", vent_rear_z,
         ", covers the fan disc=", vent_covers_fan,
         "; exhaust field x ", vent_top_x, " clear of the rails=",
         vent_top_clear_rail));
echo(str("Side margin ", side_margin, " mm = rail ", rail_w, " + flange ",
         cover_flange, " + slack; rail takes the bracket=", rail_takes_hinge,
         ", clears the PCB=", rail_clears_pcb));

echo(str("Hinge axes: display y ", scr_hinge_y, " z ", scr_hinge_z,
         " (knuckle y ", scr_knuckle_y, " in the top rail); keyboard y ",
         kbd_hinge_y, " z ", kbd_hinge_z, ", swing relief r ", kbd_swing_r));
echo(str("Display does NOT flip: glass forward, back to the stack, hung from",
         " the top edge. Working tilt ", scr_tilt_use, " deg"));
echo(scr_tilt_blocked
     ? str("Swing blocked by the folded-down keyboard at ", scr_tilt_use_max,
           " deg; corridor reopens at ", scr_tilt_reopen,
           " deg but the panel cannot get through to it. Service swing with",
           " the keyboard held clear: ", scr_service_deg, " deg")
     : str("Swing CLEAR of the folded-down keyboard to at least ",
           scr_tilt_scan, " deg - the panel's bottom edge starts ",
           scr_rise - (kbd_hinge_z + kbd_tray_t/2),
           " mm above the open tray. scr_rise_extra = ", scr_rise_extra));
echo(str("Keyboard swing ", kbd_open_deg, " deg, within hinge range=",
         kbd_hinge_ok, "; tray rake ", kbd_rake_deg,
         " deg + keyboard's own (direction unconfirmed=", !kbd_rake_known,
         ")"));

echo(str("Panel swung horizontal (service worst case) ", scr_moment_Nm,
         " N.m vs hinge hold ", hinge_hold_Nm, " N.m  margin x", hinge_margin));
echo(str("Panel hanging (working) only ", scr_moment_rest_Nm, " N.m  margin x",
         scr_rest_margin, " - no latch needed to resist gravity"));
echo(str("Screen mass est ", scr_mass, " kg, hinge limit ", scr_mass_limit, " kg"));
echo(str("TAODAN: ", kbd_leaf_near_edge, " + ", kbd_hinge_leaf[1], " + ",
         kbd_leaf_gap, " + ", kbd_hinge_leaf[1], " + ", kbd_leaf_near_edge,
         " = ", kbd_hinge_span_axis, " closes=", kbd_hinge_closes));
echo(str("Keyboard leaf ", mass_kbd_total, " kg, moment ", kbd_moment_Nm,
         " N.m vs TAODAN pair ", kbd_hold_Nm, " N.m  margin x", kbd_margin,
         "; geometry measured=", kbd_hinge_known));

echo(str("Standing mass ", mass_standing, " kg on a ", closed_t,
         " mm base; CoM y ", com_y, " z ", com_z, "; screen top y ", scr_top_y,
         " z ", scr_top_z, ", within the base=", scr_within_base));
echo(str("Tip forward ", tip_fwd_N, " N (plus the keyboard anchoring it); ",
         "tip backward bare ", tip_back_bare_N, " N -> with feet ",
         tip_back_N, " N"));
echo(str("Kickstand feet reach ", ks_reach, " mm behind the rear face; leg ",
         ks_leg_len, " mm, swings ", ks_deploy_deg,
         " deg, stows under to y ", ks_slot_y1, " of ", closed_t,
         " fits=", ks_stows));
echo(str("Desk depth deployed ", closed_t + ks_reach, " mm body+feet, ",
         closed_t + ks_reach + kbd_tray_h - (closed_t - kbd_hinge_y),
         " mm including the keyboard"));

echo(str("Body outer: ", body_outer_w, " x ", body_h, " mm  fits=",
         fits_bed(body_outer_w, body_h)));
echo(str("Split into ", split_n, ": body piece ", body_piece_w, " x ", body_h,
         "  fits=", fits_bed(body_piece_w, body_h)));
echo(str("Body top dowels: 2x Ø", ks_rod_d, "x20 (Ø", body_dowel_d, "x",
         body_dowel_span, " bores) @ rail yz=", body_dowel_rail_yz,
         ", mid pad yz=", body_dowel_mid_yz, " (pad x=", div_pad_mid_x,
         ", ok=", body_dowel_ok, ")"));
echo(str("Cover pieces ", cover_piece_w[0], " and ", cover_piece_w[1],
         " wide (seam staggered ", cover_seam_x, " off centre)  fits=",
         fits_bed(cover_piece_w[0], body_h) && fits_bed(cover_piece_w[1], body_h)));
echo(str("Cover bay flanges: left x=", cover_left_flange_x, " z=", cover_left_flange_z,
         ", wifi x=", cover_wifi_flange_x, " z=", cover_wifi_flange_z,
         " (lip=", cover_bay_lip, ", clr=", cover_bay_clr,
         ", ok=", cover_flanges_ok, ")"));
echo(str("Power button (top-right): x=", pwr_x, " y=", pwr_y,
         ", bore Ø", pwr_bore_d, " (chamf ", pwr_chamf,
         "), cap Ø", pwr_cap_d, " recessed ", pwr_cap_recess,
         " mm, cap_h=", pwr_cap_h, " chan_h=", (body_h - wall_t) - pwr_brim_floor_z,
         ", sw_gap=", pwr_cap_brim_z0 - pwr_sw_z0,
         ", backstop z=", pwr_backstop_z0, "..", pwr_sw_z0,
         ", ok=", pwr_btn_ok));
echo(str("Divider ", div_w, " x ", div_h, " (z ", div_z0, "..",
         div_z0 + div_h, ") one piece, front-bolted  fits=", div_fits_bed,
         " clears pack=", div_clears_pack, " pads_clear_mb=", div_clears_mb,
         "; bat notch x ", div_bat_slot_x, " z ", div_bat_slot_z,
         " (conn x ", bat_conn_cx, " z ", bat_conn_cz,
         ", notch_ok=", div_bat_notch_ok, ")"));
echo(str("Emergency onboard power pinhole: case (", emerg_pwr_cx, ", ",
         emerg_pwr_cz, "), Ø", emerg_pwr_d, " (boss Ø", emerg_pwr_boss_od,
         " x ", emerg_pwr_boss_h, "), ok=", emerg_pwr_ok));
echo(str("Pack chamber z ", pack_cav_z[0], "..", pack_cav_z[1],
         " holds the pack=", pack_cav_ok, " ear_fits=", bat_ear_fits,
         " tabs_fit=", bat_tabs_fit,
         "; cover flange ", cover_flange, " mm, ", len(cover_screw_xz),
         " screws, clear_seam=", cover_screws_clear_seam,
         " clear_knuckle=", cover_screws_clear_knuckle,
         " clear_wifi=", cover_screws_clear_wifi,
         " clear_left=", cover_screws_clear_left));
echo(str("Kickstand slots in the underside at x +/-", ks_track_x, ", ",
         ks_track_w, " wide, clear of the spine bar=", ks_clears_spine,
         ", pin_above_floor=", ks_pin_above_floor,
         ", leg_wall_ok=", ks_leg_wall_ok,
         ", mag Ø", ks_mag_bore_d, "x", ks_mag_bore_h, " @ y=", ks_mag_y,
         " ok=", ks_mag_ok, ", pull len=", ks_pull_len, " d=", ks_pull_d,
         " grab_ok=", ks_grab_ok));
echo(str("M.2 card hangs ", wifi_overhang,
         " mm past the PCB edge, into the rail=", wifi_in_rail,
         " -> ", wifi_side, " rail, pocket x ", wifi_pocket_x,
         " z ", wifi_pocket_z, ", boss h=", wifi_boss_h,
         " clears_div=", wifi_clears_div));
echo(str("Bolt rows run ALONG the axis: hole centres x ", hinge_row_x0,
         "..", hinge_row_x1, ", needs ", hinge_pad_need, " of ",
         shell_w/2 - board_cav_x, " solid -> fits=", hinge_row_fits));
echo(str("  bracket [FW-STP]: pivot sits ", hinge_axis_inplane,
         " in-plane (-Z) from bolt row and ", hinge_axis_to_face_l, "/",
         hinge_axis_to_face_r, " (L/R) behind in Y"));
echo(str("  display VERTICAL LAND: floor y ", scr_land_y_l, "/", scr_land_y_r,
         " (L/R), row z ", scr_land_z, " (other sign ", scr_land_alt_z,
         " is outside the body) ok=", scr_land_ok));
echo(str("    flange x ", scr_flange_x, " z ", scr_flange_z,
         ", knuckle x ", scr_knuckle_x, " y0=", scr_knuckle_y0, " z0=", scr_knuckle_z0,
         "; ", scr_insert_len, " mm inserts leave ", scr_web_behind, " mm of rail behind"));
echo(str("Screen outer: ", scr_outer_w, " x ", scr_outer_h, " x ", scr_outer_t,
         "  piece ", scr_piece_w, "  fits=", fits_bed(scr_piece_w, scr_outer_h)));
echo(str("  panel pocket ", scr_panel_w, " x ", scr_panel_h, " (r=", scr_panel_r,
         "), y ", y_scr_panel0, "..", y_scr_lip0, "; M4 (", scr_m4_xs, ") x (",
         scr_m4_zs, ") engage_ok=", scr_m4_engage_ok));
echo(str("  hinge lands y=", scr_hinge_land_a_y, "/", scr_hinge_land_b_y,
         " (L/R symmetric), holes=", scr_hinge_holes, " skin_ok=", scr_hinge_skin_ok));
echo(str("  display Option A crossing (left +x): screen x=", disp_pass_scr_x,
         " z=", disp_pass_z, ", cover notch x=", disp_pass_x, " z=",
         [disp_pass_z[0], scr_shaft_z0], ", divider=", disp_div_notch_x,
         " x ", disp_div_notch_z, " pass_ok=", disp_pass_ok));
echo(str("Keyboard tray ", kbd_tray_w, " x ", kbd_tray_h, " x ", kbd_tray_t,
         "  piece ", kbd_tray_w/2, "  fits=", fits_bed(kbd_tray_w/2, kbd_tray_h)));
echo(str("  keyboard pocket z ", kbd_z0, "..", kbd_z1, " (hinge bosses to ",
         kbd_boss_top_z, "), palm rest ", tray_palm_z, " = ",
         tray_palm_z[1] - tray_palm_z[0], " mm; fits=", tray_fits_kbd,
         ", spine clear=", tray_spine_lo_clear));
echo(str("  tray y ", y_kbd0, "..", y_kbd1, ": floor to ", tray_floor_in,
         ", palm surface ", kbd_case_top_y, ", rim ", tray_rim_y));
echo(str("  moving leaf at x +/-", kbd_leaf_move_cx, ", base leaf at x +/-",
         kbd_leaf_cx, ", apart by ", abs(kbd_leaf_cx - kbd_leaf_move_cx)));
echo(str("Shrink comp apply=", apply_shrink, " x", shrink_scale,
         " -> body prints at ", body_piece_w*shrink_scale, " mm"));

echo(str("Bezels t/r/b/l ", lcd_bez, "  lip ", scr_lip));
echo(str("Active: bezel-implied ", lcd_active_bez, " vs spec ", lcd_active_spec,
         " -> worst case ", lcd_active));
echo(str("Screen aperture ", scr_aperture, ", active sits ", lcd_active_offset_y,
         " mm above module centre (now the FAR end from the hinge)"));
echo(str("USB-C at panel (", lcd_usbc_x, ", ", lcd_usbc_y, "), ",
         lcd_usbc_z_back, " out from rear face"));
echo(str("Cable pocket ", usbc_run_x, " x ", usbc_run_y, " x ", usbc_depth,
         " mm; straight plug needs ", usbc_plug_body[0],
         " -> fits=", usbc_plug_body[0] <= usbc_run_x,
         ", depth ok=", usbc_plug_body[2] <= usbc_depth));
