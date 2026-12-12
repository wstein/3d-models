// Star Fridget
// Parametric fridge magnet: nested star rings, a solid center, a handle and a ball.
// enable_signature cuts ws-signature.svg into the bottom face.
//
// render_part selects one mesh. "all" is the print. "star", "infill", "handle"
// and "ball" are the color bodies. The *_layer / *_lower / *_upper values are
// 0.2 mm slabs for a manual filament change.
//
// Author: Werner Stein
// License: CC-BY-4.0

/* [Star] */
num_star_tips = 9;                         // [3:1:24] Number of points on every ring
star_tip_pointiness = 0.80;                // [0.1:0.05:0.9] Inner radius / outer radius. Lower is sharper.

/* [Rings] */
ring_wall_width = 0.8;                     // [0.1:0.1:10] Thickness of each star wall
ring_inner_taper_reduction = 4.0;          // [0:0.1:20] How far the top of a ring shrinks inward
ring_vertical_thickness = 10;              // [1:0.5:40] Total height of the rings
innermost_ring_radius = 10;                // [1:0.5:200] Radius of the center ring
inter_ring_radial_distance = 3;            // [0.25:0.25:100] Gap between ring centers
outermost_ring_radius = 70;                // [1:1:200] Radius of the outer ring. At most 48 rings are built.

/* [Handle] */
handle_radius = 3.5;                       // [0:0.1:200] Radius of the star-shaped handle
handle_height = 25;                        // [1:0.5:200] Height of the handle tip, measured from the bed
handle_resolution = 64;                    // [3:1:256]

/* [Signature] */
enable_signature = false;                  // Cut the signature into the bottom face
signature_size = 8;                        // [1:0.1:20] Width and height of the signature
signature_offset_x = 0;                    // [-10:0.1:10]
signature_offset_y = 0;                    // [-10:0.1:10]

/* [Advanced] */
enable_drainage = true;                    // Cone through the bottom of the center so it does not hold liquid
render_part = "all";                       // [all, star, infill, handle, ball, signature, star_lower, star_upper, star_first_layer, star_last_layer, infill_first_layer, infill_last_layer, infill_lower, infill_upper]
layer_thickness = 0.2;                     // [0.08:0.04:0.4] Slab thickness for the color-change exports

assert(ring_wall_width < innermost_ring_radius, "ring wall is wider than the inner ring");
assert(inter_ring_radial_distance > 0, "ring spacing must be positive");
assert(outermost_ring_radius + 0.01 >= innermost_ring_radius, "outer ring is inside the inner ring");

function layer_count() =
    let (
        step = max(inter_ring_radial_distance, 0.25),
        span = outermost_ring_radius - innermost_ring_radius,
        count = (span < step) ? 1 : floor(span / step) + 1
    )
    min(48, count);

function layer_radius_at(i) = innermost_ring_radius + (i - 1) * max(inter_ring_radial_distance, 0.25);

half_ring_height = ring_vertical_thickness / 2;

// Radius of the center opening at the bottom face, after the wall and the taper.
infill_inner_radius = innermost_ring_radius - ring_wall_width - ring_inner_taper_reduction;

module regular_polygon(radius, sides) {
    polygon([
        for (i = [0 : sides - 1])
        let (angle = i * 360 / sides)
        [radius * cos(angle), radius * sin(angle)]
    ]);
}

module star_polygon(outer_tip_radius) {
    let (
        inner_tip_radius = outer_tip_radius * star_tip_pointiness,
        vertex_count = 2 * num_star_tips
    ) {
        polygon([
            for (i = [0 : vertex_count - 1])
            let (
                angle = i * 360 / vertex_count,
                r = (i % 2 == 0) ? outer_tip_radius : inner_tip_radius
            )
            [r * cos(angle), r * sin(angle)]
        ]);
    }
}

// One hollow star ring, mirrored through the bed plane so it runs from -height to +height.
module star_layer(outer_radius, gap, offset, height) {
    for (angle = [0, 180])
        rotate([angle, 0, 0])
            difference() {
                linear_extrude(height = height, convexity = 30, scale = (outer_radius - offset) / outer_radius)
                    star_polygon(outer_radius);

                translate([0, 0, -0.001])
                linear_extrude(height = height + 0.002, convexity = 30, scale = (outer_radius - offset - gap) / (outer_radius - gap))
                    offset(delta = -gap)
                        star_polygon(outer_radius);
            }
}

module single_star_layer(radius) {
    star_layer(radius, ring_wall_width, ring_inner_taper_reduction, half_ring_height);
}

module star_layer_by_index(i) {
    single_star_layer(layer_radius_at(i));
}

module star_all_layers() {
    color([0.7, 0.7, 0.7])
    union() {
        for (i = [1 : layer_count()])
            star_layer_by_index(i);
    }
}

// Solid that fills the hollow of the innermost ring.
module infill_solid() {
    let (
        outer_radius = innermost_ring_radius,
        gap = ring_wall_width,
        offset = ring_inner_taper_reduction,
        height = half_ring_height
    ) {
        for (angle = [0, 180])
            rotate([angle, 0, 0])
                translate([0, 0, -0.001])
                linear_extrude(height = height + 0.002, convexity = 30, scale = (outer_radius - offset - gap) / (outer_radius - gap))
                    offset(delta = -gap)
                        star_polygon(outer_radius);
    }
}

// Wide end on the bottom face, tip upward, so the hole actually opens.
module drainage_cone() {
    radius = max(infill_inner_radius, 0) * 0.7;
    if (radius > 0.2) {
        cone_height = radius / 2;
        translate([0, 0, -half_ring_height - 0.01])
            cylinder(h = cone_height, r1 = radius, r2 = 0, $fn = 32);
    }
}

module infill() {
    color([0.6, 0.6, 0.6])
    if (enable_drainage) {
        difference() {
            infill_solid();
            drainage_cone();
        }
    } else {
        infill_solid();
    }
}

module signature_part(size = 8) {
    if (enable_signature)
        color([1, 0.2, 0.2])
        translate([0, 0, -half_ring_height])
        linear_extrude(layer_thickness)
        rotate([0, 180])
        translate([signature_offset_x - size / 1.8, signature_offset_y - size / 1.8])
        offset(delta = 0.15, chamfer = true)
        resize([size, size])
        import("ws-signature.svg");
}

module signed() {
    if (enable_signature) {
        difference() {
            children();
            signature_part(signature_size);
        }
    } else {
        children();
    }
}

module slab(start_z, end_z) {
    if (end_z > start_z)
        intersection() {
            children();
            translate([-2000, -2000, start_z])
                cube([4000, 4000, end_z - start_z], center = false);
        }
}

module star_first_layer() {
    color([1, 1, 0.2])
    signed()
        slab(-half_ring_height, -half_ring_height + layer_thickness)
            star_all_layers();
}

module star_last_layer() {
    color([1, 0.2, 1])
    slab(half_ring_height - layer_thickness, half_ring_height)
        star_all_layers();
}

module star_lower() {
    color([0.2, 0.8, 0.2])
    slab(-half_ring_height + layer_thickness, 0)
        star_all_layers();
}

module star_upper() {
    color([0.2, 0.2, 0.8])
    slab(0, half_ring_height - layer_thickness)
        star_all_layers();
}

module infill_first_layer() {
    color([0.7, 0.7, 0.7])
    signed()
        slab(-half_ring_height, -half_ring_height + layer_thickness)
            infill();
}

module infill_last_layer() {
    color([0.7, 0.7, 0.7])
    slab(half_ring_height - layer_thickness, half_ring_height)
        infill();
}

module infill_lower() {
    color([0.6, 0.6, 0.6])
    slab(-half_ring_height + layer_thickness, 0)
        infill();
}

module infill_upper() {
    color([0.6, 0.6, 0.6])
    slab(0, half_ring_height - layer_thickness)
        infill();
}

module handle() {
    length = handle_height - half_ring_height;
    if (length > 0) {
        color([0.5, 0.3, 0.8])
        translate([0, 0, half_ring_height])
        linear_extrude(height = length, convexity = 30, $fn = handle_resolution)
            star_polygon(handle_radius);
    }
}

module ball() {
    color([1, 0.5, 0])
    let (r = 4)
    translate([0, 0, handle_height + r / 1.9])
    sphere(r = r, $fn = 50);
}

module assembly() {
    union() {
        star_all_layers();
        infill();
        handle();
        ball();
    }
}

if (render_part == "signature") {
    signature_part(signature_size);
} else if (render_part == "star") {
    signed() star_all_layers();
} else if (render_part == "infill") {
    signed() infill();
} else if (render_part == "star_lower") {
    star_lower();
    infill_lower();
} else if (render_part == "star_upper") {
    star_upper();
    infill_upper();
} else if (render_part == "star_first_layer") {
    star_first_layer();
} else if (render_part == "star_last_layer") {
    star_last_layer();
} else if (render_part == "infill_first_layer") {
    infill_first_layer();
} else if (render_part == "infill_last_layer") {
    infill_last_layer();
} else if (render_part == "infill_lower") {
    infill_lower();
} else if (render_part == "infill_upper") {
    infill_upper();
} else if (render_part == "handle") {
    handle();
} else if (render_part == "ball") {
    ball();
} else {
    signed() assembly();
}
