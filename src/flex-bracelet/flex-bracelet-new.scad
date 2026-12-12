// Flex Bracelet, new design: one wavy wall around a circle, twisted with height.
// The wave is narrow at the top and bottom and widest at mid height, which
// gives a rounded, spring-like ring instead of a plain cylinder.
//
// Author: Werner Stein
// License: CC-BY-4.0

/* [Size] */
wrist_circumference = 170;
hand_circumference = 210;

/* [Wave] */
wave_count = 73;           // [12:1:150] Full waves around the circle
amplitude = 2;             // [0.5:0.5:15] Radial swing to each side at mid height
min_amplitude = 0.5;       // [0.3:0.1:5] Radial swing at the top and bottom
wall_width = 0.42;         // [0.3:0.02:2]
t = 20;                    // [-60:1:60] Twist over the whole height, degrees

/* [Quality] */
layer_step = 0.2;          // [0.1:0.05:1]
turn_segments = 8;         // [4:1:24] Points per turn of the wave

d = (hand_circumference - wrist_circumference) / PI;   // Height
center_circumference = (wrist_circumference + hand_circumference) / 2;
center_radius = center_circumference / (2 * PI);
wave_length = center_circumference / wave_count;
turn_width = wave_length / 4;                          // Half width of one turn

assert(min_amplitude <= amplitude, "min_amplitude is larger than amplitude");
assert(min_amplitude >= wall_width / 2, "min_amplitude is too small for this wall");
assert((wave_length / 2) * (center_radius - amplitude) / center_radius > wall_width,
       "waves would fuse; use fewer waves or a thinner wall");

echo(height = d, center_diameter = 2 * center_radius, wave_length = wave_length);

// Smallest swing at z = 0 and z = d, largest at mid height.
function swing(z) = min_amplitude + (amplitude - min_amplitude) * sin(180 * z / d);

// Point at distance s along the circle, v away from it, rotated by spin.
function wrap(s, v, spin) =
    let (a = s / center_radius * 180 / PI + spin)
    (center_radius + v) * [cos(a), sin(a)];

// Rounded zigzag: an outer and an inner half-ellipse turn per wave, joined by
// straight legs. Unlike a steep sine, its turns never get tighter than the wall.
function centerline(z) =
    let (A = swing(z),
         h = turn_width,
         b = min(h, A),
         spin = t * z / d)
    [for (k = [0 : wave_count - 1], side = [0, 1], i = [0 : turn_segments - 1])
        let (q = i * 180 / turn_segments,
             s = k * wave_length + (2 * side + 1) * h - h * cos(q),
             v = (side == 0 ? 1 : -1) * (A - b + b * sin(q)))
        wrap(s, v, spin)];

// Both faces of the wall: first the outward offset, then the inward one.
function section(z) =
    let (p = centerline(z), n = len(p),
         normals = [for (i = [0 : n - 1])
             let (e = p[(i + 1) % n] - p[(i + n - 1) % n]) [e[1], -e[0]] / norm(e)])
    concat([for (i = [0 : n - 1]) [each p[i] + wall_width / 2 * normals[i], z]],
           [for (i = [0 : n - 1]) [each p[i] - wall_width / 2 * normals[i], z]]);

module spring_ring() {
    layers = ceil(d / layer_step);
    n = wave_count * 2 * turn_segments;
    points = [for (l = [0 : layers]) each section(l * d / layers)];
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
