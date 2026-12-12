// Flex Bracelet, new design: 2D draft of a sine wave around a circle.
//
// Author: Werner Stein
// License: CC-BY-4.0

wrist_circumference = 170;
hand_circumference = 210;
wave_count = 240;          // [1:1:400] Full waves around the circle
amplitude = 2;             // [0.5:0.5:15] Radial swing to each side of the circle
wall_width = 0.42;         // [0.1:0.02:2]
samples_per_wave = 16;     // [4:1:48]


t = 20; // [-60:1:60]
d = (hand_circumference-wrist_circumference)/3.1415926;
seg = 6; // [0:2:50]


center_circumference = (wrist_circumference + hand_circumference) / 2;
center_radius = center_circumference / (2 * PI);
samples = wave_count * samples_per_wave;

echo(center_diameter = 2 * center_radius,
     wave_length = center_circumference / wave_count);
if (center_circumference / wave_count / 2 <= wall_width)
    echo("WARNING: waves are closer than the wall width; neighboring walls merge.");

function point(i) =
    let (a = i * 360 / samples,
         r = center_radius + amplitude * sin(wave_count * a))
    r * [cos(a), sin(a)];

// One stroke per segment, so the outline stays valid where walls overlap.
module aa() {
for (i = [0 : samples - 1])
    hull() {
        translate(point(i)) circle(d = wall_width, $fn = 8);
        translate(point(i + 1)) circle(d = wall_width, $fn = 8);
    }
}

// TODO multi segmante extrude to form a spring ring instead of a cylinder. but keep top and bottom min width
linear_extrude(height = d, center = false, convexity = 10, twist = t, slices = 100)
translate([0, 0, 0])

aa();
    