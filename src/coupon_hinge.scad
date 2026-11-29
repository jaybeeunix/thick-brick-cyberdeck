// ===========================================================================
// Hinge bolt-pattern fit gauge
//
// NOTE: the hinge kit is now in hand, so question 1 below is better answered
// with calipers than with a print. What the coupon is still good for is
// question 2 - it measures THIS PRINTER's real error on a 2.5 mm pin, which
// is what sets clr_snug for every fitted feature in the project, and no
// amount of measuring the hinge will tell you that.
//
// It answers two questions at once:
//   1. Is the pattern correct?     -> does the bracket seat at all
//   2. What clearance do I need?   -> which of the three rows it seats on
//
// Three rows carry the same hole positions with progressively fatter pins.
// The loosest row that the bracket will NOT seat on tells you your printer's
// real dimensional error on a 2.5 mm pin, which then feeds clr_snug for every
// other fitted feature in the project.
//
// Print flat, pins up. No supports. A few grams, ~15 minutes.
// ===========================================================================

include <params.scad>

$fn = 64;

plate_t     = 4.0;    // gauge body thickness
pin_h       = 4.0;    // pins must clear the bracket's material thickness
margin      = 7.0;    // plastic around the outermost pins
row_gap     = 11.0;

// Pin undersize per row, relative to the nominal hole. A pin exactly the hole
// diameter never fits; these bracket the plausible range.
rows = [
    ["A", 0.30],      // loosest  - tested loose
    ["B", 0.20],      // nominal  - tested loose
    ["C", 0.10],      // tightest - calibrated clr_snug (best fit on Snapmaker U1)
];

plate_w = hinge_base_span + 2*margin;
plate_d = len(rows)*row_gap + margin;

module pin(d, h) {
    // Slight taper helps the bracket find the pin instead of jamming on the
    // first-layer elephant foot.
    cylinder(h = h, d1 = d, d2 = d - 0.3);
}

module pin_row(undersize) {
    for (i = [0 : hinge_base_holes-1]) {
        translate([hinge_base_xs[i], 0, plate_t])
            pin(hinge_base_ds[i] - undersize, pin_h);
    }
}

module label(s) {
    linear_extrude(0.6)
        text(s, size = 4, halign = "center", valign = "center",
             font = "Liberation Sans:style=Bold");
}

scale(apply_shrink ? [shrink_scale, shrink_scale, 1] : [1, 1, 1])
difference() {
    union() {
        // Body
        translate([-margin, -margin, 0])
            cube([plate_w, plate_d, plate_t]);

        // Pin rows
        for (r = [0 : len(rows)-1])
            translate([0, r*row_gap, 0]) pin_row(rows[r][1]);

        // Row labels, raised so they survive a rough first layer
        for (r = [0 : len(rows)-1])
            translate([hinge_base_span + margin/2, r*row_gap, plate_t])
                label(rows[r][0]);
    }

    // Span witness marks: two notches exactly hinge_base_span apart on the
    // front edge. Calipers across these check the printer's XY scale
    // independently of whether the bracket fits.
    for (x = [0, hinge_base_span])
        translate([x, -margin, -0.1])
            cylinder(h = plate_t + 0.2, d = 1.2);
}

echo(str("Coupon ", plate_w, " x ", plate_d, " x ", plate_t + pin_h, " mm"));
echo(str("Pin pattern span ", hinge_base_span, " mm, ",
         hinge_base_holes, " pins"));
