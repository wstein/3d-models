// Europlug to Schuko Stabilizer Adapter
// Fully parametric version with Customizer
// Based on the provided model – mechanical support only.
// Print with heat-resistant filament (PETG, ABS, ASA, PA…). No PLA under load.
// Europlug max. 2.5 A. Not a certified electrical adapter.

/* [Schuko / Outer Fit] */
outer_diameter = 38.5;            // [34:0.1:44] Outer diameter that presses into the Schuko recess
adapter_height = 18;            // [10:0.5:20] Total height of the adapter
side_notch_width = 3;           // [1:0.1:6] Width of the left/right guiding notches
side_notch_position = 31;       // [25:0.5:40] Distance parameter for the side notches
body_width = 33;                // [28:0.1:40] Width of the Europlug opening
cross_bar_height = 5;           // [2:0.1:10] Height (Y) of the horizontal bar of the body cross

side_tab_tip_diameter = 3;
side_tab_y_offset = 2;
side_tab_tip_center_z = 4;
side_tab_back_rise = 8;

/* [Europlug Opening] */
euro_height = 14.5;             // [11:0.1:20] Height of the Europlug opening
euro_chamfer_size = 26.5;         // [18:0.5:35] Size of the 45° diamond that forms the sides
euro_chamfer_angle = 45;        // [30:1:60] Angle of the side chamfers
opening_z_offset = 0.6;         // [0:0.1:3] Z-offset of the opening (thin bottom lip if >0)
opening_rounding = 1.2;         // [0:0.1:2.5] Rounding / offset of the opening edges

/* [Pins] */
pin_spacing = 19;               // [17.5:0.1:21] Center-to-center distance of the pins
pin_hole_diameter = 6.0;        // [4:0.1:8] Diameter of the pin clearance holes

/* [Outer Shape Rounding] */
outer_rounding_1 = 0.9;         // [0:0.05:2] First offset (negative = shrink)
outer_rounding_2 = 1.5;         // [0:0.05:3] Second offset (positive = expand)
outer_rounding_3 = 0.6;         // [0:0.05:2] Third offset (negative = final shrink / rounding)

/* [Advanced] */
$fn = 64;                       // Resolution for circles and offsets

// ---------------------------------------------------------------------------
// Outer body (circular Schuko fit with side notches and rounded edges)
// ---------------------------------------------------------------------------
module outer_body() {
    linear_extrude(height = adapter_height, convexity = 10)
    offset(r = -outer_rounding_3, $fn = 24)
    offset(r =  outer_rounding_2, $fn = 24)
    offset(r = -outer_rounding_1)
    difference() {
        intersection() {
            circle(d = outer_diameter, $fn = 100);
            union() {
                // Cross that defines the basic flat sides
                square(size = [100, cross_bar_height], center = true); // horizontal bar
                square(size = [body_width, 100], center = true);  // vertical bar
            }
        }
        // Side notches for Schuko guiding features
        for (deg = [0, 180])
            rotate(deg)
                translate([0, (side_notch_position + 100) / 2])
                    square([side_notch_width, 100], center = true);
    }

    for (deg = [0, 180])
    rotate(deg)
    hull() {
        translate(v=[0,side_notch_position/2-side_tab_tip_diameter/2+side_tab_y_offset,side_tab_tip_center_z])
        rotate([0,90])
        cylinder(h=side_notch_width, d=side_tab_tip_diameter, center=true);

        translate(v=[-side_notch_width/2,side_notch_position/2-1,0])
        cube([side_notch_width,1,side_tab_tip_center_z+side_tab_back_rise]);
    }
}

// ---------------------------------------------------------------------------
// Inner Europlug opening (hexagonal profile with 45° sides)
// ---------------------------------------------------------------------------
module euro_opening() {
    translate([0, 0, opening_z_offset])
    linear_extrude(height = 100 - opening_z_offset)
    offset(r =  opening_rounding, $fn = 24)
    offset(r = -opening_rounding)
    intersection() {
        // Flat top and bottom
        square(size = [100, euro_height], center = true);
        // 45° sides
        rotate(euro_chamfer_angle)
            square(size = [euro_chamfer_size, euro_chamfer_size], center = true);
    }
}

// ---------------------------------------------------------------------------
// Pin clearance holes
// ---------------------------------------------------------------------------
module pin_holes() {
    for (x = [pin_spacing / 2, -pin_spacing / 2])
        translate([x, 0, 0])
            cylinder(h = 100, d = pin_hole_diameter, $fn = 36, center = true);
}

// ---------------------------------------------------------------------------
// Final adapter
// ---------------------------------------------------------------------------
difference() {
    outer_body();
    euro_opening();
    pin_holes();
}
