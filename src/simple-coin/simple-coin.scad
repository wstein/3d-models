// Two-part coin: a cup closed by a lid whose plug fills the cavity.
// Both visible faces print against the bed.
//
// Author: Werner Stein
// License: CC-BY-4.0
//
// Slicer, 0.4 nozzle, 0.2 layers:
//   cup: 2 walls, 3 bottom layers, no top layers, no infill
//   lid: 100 % infill

/* [Export] */
part = "both";  // [both, cup, lid]

/* [Coin] */
coin_diameter = 25.7;
cup_height = 1.6;
lid_thickness = 0.4;
floor_thickness = 0.6;  // 3 bottom layers
line_width = 0.42;
walls = 2;

/* [Fit] */
plug_clearance = 0;        // per side
plug_depth_clearance = 0;

/* [Hidden] */
$fn = 180;
plug_diameter = coin_diameter - 2 * walls * line_width - 2 * plug_clearance;
plug_height = cup_height - floor_thickness - plug_depth_clearance;

module disc(height) {
    cylinder(h = height, d = coin_diameter);
}

module cup() {
    disc(cup_height);
}

module lid() {
    disc(lid_thickness);
    translate([0, 0, lid_thickness])
        cylinder(h = plug_height, d = plug_diameter);
}

if (part != "lid")
    cup();
if (part != "cup")
    translate([part == "both" ? coin_diameter + 5 : 0, 0, 0])
        lid();
