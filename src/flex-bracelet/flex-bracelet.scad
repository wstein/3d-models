// Flex Bracelet: one wavy wall around the wrist, printed flat without supports.
// The band is a circle or an oval. The inner and outer side have their own
// height profile (how far the waves swing from bottom to top). The inner side
// is sized from the wrist, so the narrowest opening is wrist + fit_ease.
//
// render_part "all" is the bracelet. "coupon" is an arc of it, to test material
// and settings before printing the whole band. "vase" is a filled body for the
// slicer's spiral vase mode, which prints its outline as one continuous wall.
//
// Author: Werner Stein
// License: CC-BY-4.0

/* [Wrist] */
wrist_circumference = 170; // [100:1:260]
fit_ease = 2;              // [0:0.5:20] Added to the wrist for the inner opening
hand_circumference = 210;  // [120:1:320] Fit check only, does not change the size

/* [Shape] */
shape = "oval";    // [circle, oval]
oval_ratio = 1.2;          // [1:0.05:2] Width / depth of an oval
inner_profile = "round";    // [sine, round, flat]
outer_profile = "round";    // [sine, round, flat]
band_height = 12.7;        // [4:0.1:40]

/* [Width] */
// Wall trough to crest, outer edges included.
contact_width = 5;         // [2:0.5:20] At the top and bottom faces (print bed)
middle_width = 12;          // [2:0.5:25] At mid height, not less than contact_width

/* [Wave] */
wave_pitch = 2.6;          // [1.5:0.1:10] Target length of one wave
fin_lean = 30;             // [-40:1:40] Slant of the waves from vertical, degrees

/* [Print] */
wall_width = 0.45;         // [0.3:0.01:2] True wall thickness, also when leaning
layer_step = 0.5;          // [0.1:0.05:1]
first_layer_width = 0.52;  // [0.3:0.01:2] Wall on the bed, not below the first layer line width
first_layer_height = 0.2;  // [0.1:0.04:0.4]
turn_segments = 8;         // [4:1:24] Points per turn of the wave
render_part = "all";       // [all, coupon, vase]
coupon_angle = 60;         // [20:5:180] Arc of the test segment, degrees

table_size = 720;

// --- Base curves -----------------------------------------------------------

inner_circumference = wrist_circumference + fit_ease;
q = shape == "oval" ? oval_ratio : 1;

// Ramanujan: ellipse perimeter = semi_depth * unit_perimeter(width / depth).
function unit_perimeter(q) = PI * (3 * (q + 1) - sqrt((3 * q + 1) * (q + 3)));

wrist_b = inner_circumference / unit_perimeter(q);  // Semi-depth
wrist_a = q * wrist_b;                                 // Semi-width

// --- Swing and waves -------------------------------------------------------

// Swing of the wall centerline to each side of the middle line.
swing_max = (middle_width - wall_width) / 2;
swing_min = (contact_width - wall_width) / 2;
// The wall centerline at the largest swing touches the wrist curve.
middle_offset = swing_max + wall_width / 2;

// Point on the middle line for the ellipse parameter phi, and its normal.
function normal_at(phi) =
    let (n = [wrist_b * cos(phi), wrist_a * sin(phi)]) n / norm(n);
function middle_at(phi) =
    [wrist_a * cos(phi), wrist_b * sin(phi)] + middle_offset * normal_at(phi);

// Arc length of the middle line, to space the waves evenly on an oval.
function running_sum(v, i = 0, acc = 0, out = [0]) =
    i == len(v) ? out : running_sum(v, i + 1, acc + v[i], concat(out, [acc + v[i]]));

phi_length = running_sum([for (i = [0 : table_size - 1])
    norm(middle_at((i + 1) * 360 / table_size) - middle_at(i * 360 / table_size))]);
middle_length = phi_length[table_size];
length_to_phi = [for (i = [0 : table_size]) [phi_length[i], i * 360 / table_size]];
// Inverse table with even steps, so each later lookup is a single index.
phi_table = [for (i = [0 : table_size]) lookup(i * middle_length / table_size, length_to_phi)];

function phi_at(s) =
    let (x = (s / middle_length - floor(s / middle_length)) * table_size,
         i = floor(x))
    phi_table[i] + (x - i) * (phi_table[i + 1] - phi_table[i]);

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

assert(shape == "circle" || shape == "oval", "unknown shape");
assert(len([for (p = [inner_profile, outer_profile])
            if (p == "sine" || p == "round" || p == "flat") p]) == 2, "unknown profile");
assert(hand_circumference >= wrist_circumference, "the hand is smaller than the wrist");
assert(contact_width >= 2 * wall_width, "contact_width is too small for this wall");
assert(middle_width >= contact_width, "middle_width is smaller than contact_width");
assert(abs(fin_lean) <= 40, "fin_lean must be between -40 and 40");
if (fin_lean != 0)
    echo("Leaning walls: slice with the Arachne wall generator.");
// A leaning wall is cut at an angle, so its outline in one layer is wider.
lean_width = wall_width / cos(fin_lean);
// Waves are closest on the inner side, where the curve is tightest.
tightest_radius = wrist_b * wrist_b / wrist_a;
assert(wave_length / 2 * tightest_radius / (tightest_radius + middle_offset) > lean_width,
       "waves would fuse; raise wave_pitch or use a thinner wall");

// Rough guided-beam estimate of the strain while passing over the hand.
wave_stretch = max(0, hand_circumference - inner_circumference) / wave_count;
function strain(depth) = 3 * wall_width * (wave_stretch / 2) / (depth * depth);
rim_strain = strain(swing(inner_profile, 0) + swing(outer_profile, 0));
mid_strain = strain(swing(inner_profile, band_height / 2) + swing(outer_profile, band_height / 2));

echo(inner_circumference = inner_circumference,
     inner_size = [2 * wrist_a, 2 * wrist_b],
     outer_size = [2 * (wrist_a + middle_offset + swing_max),
                   2 * (wrist_b + middle_offset + swing_max)],
     wave_count = wave_count,
     strain_percent_mid_and_rim = [100 * mid_strain, 100 * rim_strain]);
if (rim_strain > 0.04)
    echo("WARNING: the rims may not stretch over the hand. Raise contact_width.");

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
             phi = phi_at(s),
             p = middle_at(phi),
             n = normal_at(phi),
             v = side == 0 ? a_out - b_out + b_out * sin(t)
                           : -(a_in - b_in) - b_in * sin(t))
        p + v * n];

function unit(v) = v / norm(v);

// Offset of a corner that keeps both neighboring edges exactly 1 away.
function miter(a, b) = (a + b) / (1 + a * b);

// A wall that moves sideways as it rises, through lean or a changing profile,
// is cut at an angle. This widens its outline to keep the true thickness.
// velocity is how far the centerline point moves per mm of height.
function slant_factor(normal, velocity) =
    let (shift = unit(normal) * velocity) sqrt(1 + shift * shift);

// Both faces of the wall: first the outward offset, then the inward one.
function section(z) =
    let (lo = max(0, z - 0.01),
         hi = min(band_height, z + 0.01),
         below = centerline(lo),
         above = centerline(hi),
         p = centerline(z),
         // The wall on the bed is never narrower than first_layer_width.
         least = z <= first_layer_height ? first_layer_width : 0,
         n = len(p),
         edge = [for (i = [0 : n - 1])
             let (e = unit(p[(i + 1) % n] - p[i])) [e[1], -e[0]]],
         offsets = [for (i = [0 : n - 1])
             let (m = miter(edge[(i + n - 1) % n], edge[i]))
             max(least, wall_width * slant_factor(m, (above[i] - below[i]) / (hi - lo)))
             / 2 * m])
    concat([for (i = [0 : n - 1]) [each p[i] + offsets[i], z]],
           [for (i = [0 : n - 1]) [each p[i] - offsets[i], z]]);

module spring_ring() {
    // The first layer has its own wall width, then a short step back.
    top_of_step = first_layer_height + 0.01;
    steps = ceil((band_height - top_of_step) / layer_step);
    zs = concat([0, first_layer_height],
                [for (l = [0 : steps]) top_of_step + l * (band_height - top_of_step) / steps]);
    layers = len(zs) - 1;
    n = wave_count * 2 * turn_segments;
    points = [for (z = zs) each section(z)];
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

// Spiral vase mode: the slicer traces the outline, half a line inside it, so the
// outline sits half a wall outside the centerline. The line width is fixed by
// the slicer, so lean and profile slope cannot be compensated here.
function vase_outline(z) =
    let (p = centerline(z), n = len(p),
         edge = [for (i = [0 : n - 1])
             let (e = unit(p[(i + 1) % n] - p[i])) [e[1], -e[0]]])
    [for (i = [0 : n - 1])
        [each p[i] + wall_width / 2 * miter(edge[(i + n - 1) % n], edge[i]), z]];

module vase_body() {
    layers = ceil(band_height / layer_step);
    n = wave_count * 2 * turn_segments;
    points = [for (l = [0 : layers]) each vase_outline(l * band_height / layers)];
    function id(l, i) = l * n + i % n;
    faces = concat(
        [for (l = [0 : layers - 1], i = [0 : n - 1])
            [id(l, i), id(l + 1, i), id(l + 1, i + 1), id(l, i + 1)]],
        [[for (i = [n - 1 : -1 : 0]) id(layers, i)]],
        [[for (i = [0 : n - 1]) id(0, i)]]
    );
    polyhedron(points, faces, convexity = 12);
}

if (render_part == "vase")
    vase_body();
else if (render_part == "coupon")
    intersection() {
        spring_ring();
        linear_extrude(height = band_height, convexity = 2)
            polygon(concat([[0, 0]], [for (i = [0 : 8])
                2 * (wrist_a + middle_width + wave_pitch)
                * [cos(i * coupon_angle / 8), sin(i * coupon_angle / 8)]]));
    }
else
    spring_ring();
