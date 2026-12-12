// Flex Bracelet, new design: one wavy wall around the wrist.
// The inner and outer side have their own height profile (how far the waves
// swing from bottom to top). The inner side is sized from the wrist, so the
// narrowest opening is wrist + fit_ease.
//
// Author: Werner Stein
// License: CC-BY-4.0

/* [Wrist] */
wrist_circumference = 170; // [100:1:260]
fit_ease = 2;              // [0:0.5:20] Added to the wrist for the inner opening
hand_circumference = 210;  // [120:1:320] Fit check only, does not change the size

/* [Shape] */
inner_profile = "sine";    // [sine, round, flat]
outer_profile = "sine";    // [sine, round, flat]
band_height = 12.7;        // [4:0.1:40]

/* [Wave] */
wave_pitch = 2.6;          // [1.5:0.1:10] Target length of one wave
swing_ratio = 0.77;        // [0.2:0.01:3] Largest swing per side / wave_pitch
rim_swing = 0.25;          // [0.1:0.05:1] Swing at top and bottom / largest swing
fin_lean = 40;             // [-60:1:60] Slant of the waves from vertical, degrees

/* [Print] */
wall_width = 0.42;         // [0.3:0.02:2]
layer_step = 0.2;          // [0.1:0.05:1]
turn_segments = 8;         // [4:1:24] Points per turn of the wave

inner_circumference = wrist_circumference + fit_ease;
wrist_radius = inner_circumference / (2 * PI);

// --- Swing and waves -------------------------------------------------------

swing_max = swing_ratio * wave_pitch;
swing_min = rim_swing * swing_max;
// The wall centerline at the largest swing touches the wrist curve.
middle_offset = swing_max + wall_width / 2;

middle_radius = wrist_radius + middle_offset;
middle_length = 2 * PI * middle_radius;

wave_count = round(middle_length / wave_pitch);
wave_length = middle_length / wave_count;
turn_width = wave_length / 4;          // Half width of one turn along the band

// 0 at the rims, 1 at mid height (flat: 1 everywhere).
function profile_value(kind, z) =
    let (x = 2 * z / band_height - 1, c = 0.9, edge = sqrt(1 - c * c))
    kind == "flat" ? 1 :
    kind == "round" ? (sqrt(1 - c * c * x * x) - edge) / (1 - edge) :
    cos(90 * x);

function swing(kind, z) = swing_min + (swing_max - swing_min) * profile_value(kind, z);

// --- Checks ----------------------------------------------------------------

assert(len([for (p = [inner_profile, outer_profile])
            if (p == "sine" || p == "round" || p == "flat") p]) == 2, "unknown profile");
assert(hand_circumference >= wrist_circumference, "the hand is smaller than the wrist");
assert(swing_min >= wall_width / 2, "swing at the rims is too small for this wall");
assert(wave_length / 2 * wrist_radius / middle_radius > wall_width,
       "waves would fuse; raise wave_pitch or use a thinner wall");

// Rough guided-beam estimate of the strain while passing over the hand.
wave_stretch = max(0, hand_circumference - inner_circumference) / wave_count;
function strain(depth) = 3 * wall_width * (wave_stretch / 2) / (depth * depth);
rim_strain = strain(swing(inner_profile, 0) + swing(outer_profile, 0));
mid_strain = strain(swing(inner_profile, band_height / 2) + swing(outer_profile, band_height / 2));

echo(inner_circumference = inner_circumference,
     inner_diameter = 2 * wrist_radius,
     outer_diameter = 2 * (middle_radius + swing_max),
     wave_count = wave_count,
     strain_percent_mid_and_rim = [100 * mid_strain, 100 * rim_strain]);
if (rim_strain > 0.04)
    echo("WARNING: the rims may not stretch over the hand. Raise rim_swing or use a flat profile.");

// --- Geometry --------------------------------------------------------------

// Rounded zigzag at height z: an outer and an inner half-ellipse turn per wave,
// joined by straight legs.
function centerline(z) =
    let (a_in = swing(inner_profile, z),
         a_out = swing(outer_profile, z),
         h = turn_width,
         b_in = min(h, a_in),
         b_out = min(h, a_out),
         slide = z * tan(fin_lean))
    [for (k = [0 : wave_count - 1], side = [0, 1], i = [0 : turn_segments - 1])
        let (t = i * 180 / turn_segments,
             s = slide + k * wave_length + (2 * side + 1) * h - h * cos(t),
             a = s / middle_radius * 180 / PI,
             v = side == 0 ? a_out - b_out + b_out * sin(t)
                           : -(a_in - b_in) - b_in * sin(t))
        (middle_radius + v) * [cos(a), sin(a)]];

// Both faces of the wall: first the outward offset, then the inward one.
function section(z) =
    let (p = centerline(z), n = len(p),
         normals = [for (i = [0 : n - 1])
             let (e = p[(i + 1) % n] - p[(i + n - 1) % n]) [e[1], -e[0]] / norm(e)])
    concat([for (i = [0 : n - 1]) [each p[i] + wall_width / 2 * normals[i], z]],
           [for (i = [0 : n - 1]) [each p[i] - wall_width / 2 * normals[i], z]]);

module spring_ring() {
    layers = ceil(band_height / layer_step);
    n = wave_count * 2 * turn_segments;
    points = [for (l = [0 : layers]) each section(l * band_height / layers)];
    // Point index: layer l, face f (0 outward, 1 inward), position i.
    function id(l, f, i) = l * 2 * n + f * n + i % n;
    faces = concat(
        [for (l = [0 : layers - 1], i = [0 : n - 1])
            [id(l, 0, i), id(l + 1, 0, i), id(l + 1, 0, i + 1), id(l, 0, i + 1)]],
        [for (l = [0 : layers - 1], i = [0 : n - 1])
            [id(l, 1, i), id(l, 1, i + 1), id(l + 1, 1, i + 1), id(l + 1, 1, i)]],
        [for (i = [0 : n - 1])
            [id(layers, 0, i + 1), id(layers, 0, i), id(layers, 1, i), id(layers, 1, i + 1)]],
        [for (i = [0 : n - 1])
            [id(0, 0, i), id(0, 0, i + 1), id(0, 1, i + 1), id(0, 1, i)]]
    );
    polyhedron(points, faces, convexity = 12);
}

spring_ring();
