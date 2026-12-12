// Flex Bracelet
// Parametric fidget bracelet: one closed band of U-shaped springs that
// stretches over the hand and relaxes on the wrist. Prints flat, no supports.
//
// render_part "all" is the bracelet. "coupon" is a short straight piece of the
// same spring, to test material and settings before printing the whole band.
//
// Author: Werner Stein
// License: CC-BY-4.0

/* [Size] */
wrist_circumference = 170;   // [100:1:260] Inner circumference at rest
hand_circumference = 210;    // [120:1:320] Widest part of the hand with the thumb tucked in

/* [Spring] */
wave_count = 36;             // [12:1:80] Number of springs around the band
wave_depth = 7;              // [3:0.5:15] Radial travel of the centerline
wall_width = 0.84;           // [0.4:0.02:2] Two 0.42 mm lines

/* [Band] */
band_height = 8;             // [3:0.5:30]
edge_relief = 0.1;           // [0:0.02:0.3] Width removed per side on the first and last 0.2 mm

/* [Advanced] */
render_part = "all";         // [all, coupon]
coupon_waves = 6;            // [2:1:12]
arc_segments = 12;           // [4:1:48] Segments per half turn

edge_height = 0.2;
rest_inner_radius = wrist_circumference / (2 * PI);
center_radius = rest_inner_radius + wall_width / 2 + wave_depth / 2;
wave_length = 2 * PI * center_radius / wave_count;
bend_radius = wave_length / 4;
// Wavelength shrinks toward the inside of the ring.
inner_wave_length = wave_length * (center_radius - wave_depth / 2) / center_radius;

// Opening each wave needs to pass the hand, and a rough guided-beam strain.
wave_stretch = (hand_circumference - wrist_circumference) / wave_count;
strain = 3 * wall_width * (wave_stretch / 2) / (wave_depth * wave_depth);

assert(hand_circumference >= wrist_circumference, "the hand is smaller than the wrist");
assert(wave_depth >= wave_length / 2, "wave_depth is too small for this wave_count; raise it or add waves");
assert(inner_wave_length / 2 - wall_width >= 0.6, "springs would fuse; use fewer waves or a thinner wall");
assert(band_height > 2 * edge_height, "band_height is too small");

echo(rest_inner_diameter = 2 * rest_inner_radius,
     outer_diameter = 2 * (center_radius + wave_depth / 2 + wall_width / 2),
     wave_stretch = wave_stretch,
     estimated_strain_percent = 100 * strain);
if (strain > 0.04)
    echo("WARNING: high estimated strain. Use more waves, a deeper wave or a thinner wall.");

// Centerline of one wave as [position along the band, radial offset]:
// outer U-turn, straight leg, inner U-turn, straight leg to the next wave.
function wave_points(k) =
    let (x0 = k * wave_length, r = bend_radius, top = wave_depth / 2 - r)
    concat(
        [for (i = [0 : arc_segments - 1])
            let (a = 180 - i * 180 / arc_segments)
            [x0 + r + r * cos(a), top + r * sin(a)]],
        [for (i = [0 : arc_segments - 1])
            let (a = 180 + i * 180 / arc_segments)
            [x0 + 3 * r + r * cos(a), -top + r * sin(a)]]
    );

function path(waves) = [for (k = [0 : waves - 1]) each wave_points(k)];

// Unit normal at point i of a closed or open path.
function normal(p, i, closed) =
    let (n = len(p),
         a = closed ? p[(i + n - 1) % n] : p[max(i - 1, 0)],
         b = closed ? p[(i + 1) % n] : p[min(i + 1, n - 1)],
         // The closed path wraps around by the full band length.
         wa = closed && i == 0 ? [wave_count * wave_length, 0] : [0, 0],
         wb = closed && i == n - 1 ? [wave_count * wave_length, 0] : [0, 0],
         d = (b + wb) - (a - wa))
    [-d[1], d[0]] / norm(d);

function offset_path(p, off, closed) =
    [for (i = [0 : len(p) - 1]) p[i] + off * normal(p, i, closed)];

// Wrap [position, offset] around the ring.
function to_ring(q) =
    let (a = q[0] / center_radius * 180 / PI, r = center_radius + q[1])
    [r * cos(a), r * sin(a)];

module ring_profile(width) {
    p = path(wave_count);
    n = len(p);
    outer = [for (q = offset_path(p, width / 2, true)) to_ring(q)];
    inner = [for (q = offset_path(p, -width / 2, true)) to_ring(q)];
    polygon(concat(outer, inner),
            [[for (i = [0 : n - 1]) i], [for (i = [0 : n - 1]) n + i]]);
}

// Straight piece with a grip tab at each end.
module coupon_profile(width) {
    p = concat(path(coupon_waves), [[coupon_waves * wave_length, wave_depth / 2 - bend_radius]]);
    left = offset_path(p, width / 2, false);
    right = offset_path(p, -width / 2, false);
    polygon(concat(left, [for (i = [len(p) - 1 : -1 : 0]) right[i]]));

    tab = 8;
    for (x = [-tab, coupon_waves * wave_length - width / 2])
        translate([x + (x < 0 ? width / 2 : 0), -wave_depth / 2 - wall_width / 2])
            square([tab, wave_depth + wall_width]);
}

// Extrude the profile, slightly narrower on the first and last edge_height.
module band() {
    slabs = [
        [0, edge_height, wall_width - 2 * edge_relief],
        [edge_height, band_height - edge_height, wall_width],
        [band_height - edge_height, band_height, wall_width - 2 * edge_relief]
    ];
    for (s = slabs)
        translate([0, 0, s[0]])
            linear_extrude(height = s[1] - s[0], convexity = 10)
                if (render_part == "coupon")
                    coupon_profile(s[2]);
                else
                    ring_profile(s[2]);
}

band();
