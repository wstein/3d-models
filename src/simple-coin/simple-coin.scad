// Two-part coin: a cup closed by a lid whose plug fills the cavity.
// Both visible faces print against the bed.
//
// Author: Werner Stein
// License: CC-BY-4.0
//
// Slicer, 0.4 nozzle, 0.2 layers:
//   The cavity is modeled, so a standard profile works for both parts.
// For three colors, export render_part = "coin", "inlay" and "ring" of the
// same part and load them as one object.

/* [Export] */
part = "both";  // [both, cup, lid]
render_part = "all";  // [all, coin, inlay, ring]

/* [Coin] */
coin_diameter = 25.7;
cup_height = 1.6;
lid_thickness = 0.4;
floor_thickness = 0.8;  // 4 layers
line_width = 0.42;
walls = 2;
edge_chamfer = 0.3;

/* [Fit] */
plug_clearance = 0.0;        // [0:0.05:1]
plug_depth_clearance = 0.2;  // [0:0.05:1]

/* [Faces] */
heads_text = "2";  // on the cup
tails_text = "2";  // on the lid
text_size = 13;
text_font = "Liberation Sans:style=Bold";
engrave_depth = 0.3;  // 0 = blank faces
dot_count = 24;       // 0 = no dots
dot_diameter = 1.2;
dot_radius = 11.4;    // from the center to each dot
ring_width = 0.84;    // 0 = no ring; then do not export render_part "ring"
ring_radius = 9.62;   // to the middle of the ring

/* [Colors] */
coin_color = "silver";
inlay_color = "black";
ring_color = "black";

/* [Hidden] */
$fn = 180;
cavity_diameter = coin_diameter - 2 * walls * line_width;
cavity_depth = cup_height - floor_thickness;
plug_diameter = cavity_diameter - 2 * plug_clearance;
plug_height = cavity_depth - plug_depth_clearance;

// Disc with a 45 degree chamfer on the bed face
module face_disc(height) {
    cylinder(h = edge_chamfer, d1 = coin_diameter - 2 * edge_chamfer, d2 = coin_diameter);
    translate([0, 0, edge_chamfer])
        cylinder(h = height - edge_chamfer, d = coin_diameter);
}

module cup() {
    difference() {
        face_disc(cup_height);
        translate([0, 0, floor_thickness])
            cylinder(h = cavity_depth + 1, d = cavity_diameter);
    }
}

module lid() {
    face_disc(lid_thickness);
    translate([0, 0, lid_thickness])
        cylinder(h = plug_height, d = plug_diameter);
}

// Mirrored, so it reads correctly on the bed face
module letter(label) {
    mirror([1, 0, 0])
        text(label, size = text_size, font = text_font,
             halign = "center", valign = "center");
}

module dots() {
    if (dot_count > 0)
        for (i = [0 : dot_count - 1])
            rotate(i * 360 / dot_count)
                translate([dot_radius, 0])
                    circle(d = dot_diameter);
}

// Everything recessed in the inlay color
module symbol(label) {
    if (engrave_depth > 0)
        linear_extrude(engrave_depth) {
            letter(label);
            dots();
        }
}

// Recessed in the third color; the letter wins where they overlap
module ring(label) {
    if (engrave_depth > 0 && ring_width > 0)
        linear_extrude(engrave_depth)
            difference() {
                circle(r = ring_radius + ring_width / 2);
                circle(r = ring_radius - ring_width / 2);
                letter(label);
            }
}

module minted(label) {
    if (render_part == "all" || render_part == "coin")
        color(coin_color) render(convexity = 8)
            difference() {
                children();
                symbol(label);
                ring(label);
            }
    if (render_part == "all" || render_part == "inlay")
        color(inlay_color) render(convexity = 8)
            intersection() {
                children();
                symbol(label);
            }
    if (render_part == "all" || render_part == "ring")
        color(ring_color) render(convexity = 8)
            intersection() {
                children();
                ring(label);
            }
}

if (part != "lid")
    minted(heads_text) cup();
if (part != "cup")
    translate([part == "both" ? coin_diameter + 5 : 0, 0, 0])
        minted(tails_text) lid();
