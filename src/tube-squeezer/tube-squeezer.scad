// Tube Squeezer
// Two rigid jaws with one cross section swept around both ends.
// Thread the flat end of the tube through the slot and slide it along.
// Prints flat without supports.
//
// Author: Werner Stein
// License: CC-BY-4.0

/* [Jaws] */
slot_length = 54;       // [20:1:120] Between the centers of the two eyes
slot_gap = 0.6;         // [0.2:0.05:1.5] Gap between the jaws at the ends
jaw_camber = 0;         // [0:0.05:0.6] Narrows the gap toward the middle by this much
crown_diameter = 20;    // [10:1:100] Curve of the faces that press on the tube
facet_diameter = 9.0;   // [6:0.5:20] Octagon that shapes the outside
facet_spacing = 5.0;    // [2:0.5:12] Distance between the two octagons

/* [Ends] */
eye_diameter = 3;       // [2:0.5:5] Round relief at both ends of the slot
slot_lead_in = 1;       // [0:0.1:3] Length of the funnel from the slot into each eye
edge_chamfer = 0.8;     // [0:0.1:1.5] Edge break around the eyes

/* [Colors] */
layer_height = 0.2;     // [0.08:0.04:0.4] Slicer layer height
color_layers = 12;      // [0:1:20] Layers in the bottom and in the top color
bottom_color = "red";
center_color = "white";
top_color = "blue";
render_part = "all";    // [all, bottom, center, top]

/* [Hidden] */
$fn = 100;
stations = 80;          // Steps along the slot
rows = 40;              // Steps over the height of the slot faces

octagon_reach = facet_diameter / 2 * cos(22.5);
jaw_height = 2 * octagon_reach;
jaw_outer = facet_spacing / 2 + octagon_reach;  // From the slot center line
eye_radius = eye_diameter / 2;

// Half width of the slot at position x along it and height y from the middle.
function slot_half(x, y) =
    let (gap = slot_gap - jaw_camber * (1 - pow(2 * x / slot_length, 2)))
    gap / 2 + crown_diameter / 2 - sqrt(pow(crown_diameter / 2, 2) - y * y);

assert(slot_gap - jaw_camber >= 0.2, "jaw_camber closes the slot");
assert(eye_radius > slot_half(slot_length / 2, jaw_height / 2),
       "eye_diameter is too small to take in the slot ends");
assert(eye_radius + edge_chamfer < jaw_outer - 1, "eye_diameter is too large");
echo(gap_at_ends = slot_gap, gap_in_middle = slot_gap - jaw_camber,
     size = [slot_length + 2 * jaw_outer, 2 * jaw_outer, jaw_height]);

// Outside of the cross section: x is across the jaws, y is the height.
module outer_section() {
    for (offset_x = [-facet_spacing / 2, facet_spacing / 2])
        translate([offset_x, 0]) rotate(22.5)
            circle(d = facet_diameter, $fn = 8);
}

// The outside: straight along the jaws, half a turn around each end.
module stadium() {
    rotate([90, 0, 90])
        linear_extrude(slot_length, center = true, convexity = 4)
            outer_section();
    for (end = [-1, 1])
        translate([end * slot_length / 2, 0, 0])
            rotate(end * -90)
                rotate_extrude(angle = 180, convexity = 4)
                    intersection() {
                        outer_section();
                        translate([0, -jaw_height]) square([jaw_outer + 1, 2 * jaw_height]);
                    }
}

// The space between the jaws, as one loft. Its ends lie inside the eyes.
module slot_cutter() {
    top = jaw_height / 2 + 0.01;
    n = 2 * (rows + 1);
    function x_at(i) = (i / stations - 0.5) * slot_length;
    function y_at(j) = (2 * j / rows - 1) * top;
    points = [
        for (i = [0 : stations]) each concat(
            [for (j = [0 : rows]) [x_at(i), slot_half(x_at(i), y_at(j)), y_at(j)]],
            [for (j = [rows : -1 : 0]) [x_at(i), -slot_half(x_at(i), y_at(j)), y_at(j)]])
    ];
    function id(i, k) = i * n + k % n;
    faces = concat(
        [for (i = [0 : stations - 1], k = [0 : n - 1])
            [id(i, k), id(i + 1, k), id(i + 1, k + 1), id(i, k + 1)]],
        [[for (k = [0 : n - 1]) id(0, k)]],
        [[for (k = [n - 1 : -1 : 0]) id(stations, k)]]
    );
    polyhedron(points, faces, convexity = 6);
}

// Outline of an eye with its funnel, grown by o: a teardrop that points along
// the slot (toward -x). The straight sides are tangent to the circle.
function eye_outline(o) =
    let (w = slot_gap / 2,
         a = eye_radius + slot_lead_in,         // Funnel tip from the eye center
         t = atan2(w, -a) - acos(eye_radius / norm([a, w])),
         r = eye_radius + o,
         y = (slot_gap - jaw_camber) / 4,       // Ends inside the empty slot
         x = (r - y * sin(t)) / cos(t),
         n = $fn)
    concat([[x, -y]],
           [for (i = [0 : n]) r * [cos(-t + 2 * t * i / n), sin(-t + 2 * t * i / n)]],
           [[x, y]]);

// One chamfer around the whole rim of the eye, top and bottom, as one loft.
module eye_hole() {
    c = edge_chamfer;
    h = jaw_height / 2;
    over = 0.01;
    levels = c > 0
        ? [[-h - over, c + over], [-h + c, 0], [h - c, 0], [h + over, c + over]]
        : [[-h - over, 0], [h + over, 0]];
    n = len(eye_outline(0));
    points = [for (l = levels, p = eye_outline(l[1])) [p[0], p[1], l[0]]];
    function id(l, i) = l * n + i % n;
    faces = concat(
        [for (l = [0 : len(levels) - 2], i = [0 : n - 1])
            [id(l, i), id(l + 1, i), id(l + 1, i + 1), id(l, i + 1)]],
        [[for (i = [n - 1 : -1 : 0]) id(len(levels) - 1, i)]],
        [[for (i = [0 : n - 1]) id(0, i)]]
    );
    polyhedron(points, faces, convexity = 4);
}

module squeezer_body() {
    translate([0, 0, jaw_height / 2])
        difference() {
            stadium();
            slot_cutter();
            for (end = [-1, 1])
                translate([end * slot_length / 2, 0, 0])
                    scale([end, 1, 1]) eye_hole();
        }
}

// Heights of the two color changes. The top one is counted in whole layers
// from the last layer the slicer prints. Both are nudged by less than a layer,
// because a color boundary exactly at a chamfer edge breaks the mesh.
nudge = 0.01;
bottom_top = color_layers > 0 ? color_layers * layer_height + nudge : 0;
top_bottom = color_layers > 0
    ? (round(jaw_height / layer_height) - color_layers) * layer_height + nudge
    : jaw_height;

assert(bottom_top <= top_bottom, "color_layers is too large");

// The part of the body between two heights.
module color_band(from, to, band_color) {
    if (to > from)
        color(band_color) render(convexity = 8)    // Else F5 shows one color
            intersection() {
                squeezer_body();
                translate([-500, -500, from]) cube([1000, 1000, to - from]);
            }
}

module tube_squeezer(part = "all") {
    if (part == "all" || part == "bottom")
        color_band(0, bottom_top, bottom_color);
    if (part == "all" || part == "center")
        color_band(bottom_top, top_bottom, center_color);
    if (part == "all" || part == "top")
        color_band(top_bottom, jaw_height, top_color);
}

tube_squeezer(render_part);
