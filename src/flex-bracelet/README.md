# Flex Bracelet

A parametric fidget bracelet made of one wavy wall. It is widest at mid height,
narrows towards the top and bottom, and stretches to pass over the hand.

> Print in PETG; PLA is likely to crack. This is a toy, not jewelry rated for
> skin contact or load. Take it off if it pinches or leaves marks, and keep it
> away from small children. It has not been test printed yet.

![Preview of flex-bracelet](../../docs/flex-bracelet/preview.png)

## Variants (presets)
| Preset | Wrist / hand circumference | Shape |
| --- | --- | --- |
| Default (medium) | 170 / 210 mm | oval |
| `Small` | 155 / 195 mm | oval |
| `Large` | 185 / 225 mm | oval |
| `Round` | 170 / 210 mm | circle |

## Parameters
| Parameter | Effect |
| --- | --- |
| `wrist_circumference`, `fit_ease` | The narrowest inner opening is their sum. |
| `hand_circumference` | Fit check only; it does not change the size. |
| `shape`, `oval_ratio` | Circle or oval. |
| `inner_profile`, `outer_profile` | How each side swells: `sine`, `round` or `flat`. |
| `band_height` | Height of the band. |
| `contact_width` | Width of the wave on the top and bottom faces. |
| `middle_width` | Width of the wave at mid height. |
| `wave_pitch` | Length of one wave. The wave count follows from it. |
| `fin_lean` | Slant of the waves, -50 to 50 degrees, 40 by default. |
| `wall_width` | True wall thickness. Set it to your slicer's line width. Where the wall leans or the profile is steep, the outline in a layer is wider. |
| `first_layer_width`, `first_layer_height` | Wider wall on the bed. Keep the width at or above the first layer line width. |

OpenSCAD prints sizes and a rough strain estimate to the console.

## Test segment
`render_part = "coupon"` (published as `flex-bracelet-part-coupon.stl`) is an
arc of the band. Print it first and flex it to check material and settings.

## Spiral vase mode
`render_part = "vase"` (published as `flex-bracelet-part-vase.stl`) looks like
a solid disc on purpose. In the slicer set:

- **Spiral vase** on, **bottom layers 0**.
- **Line width** 0.45 mm.

The result is one continuous wall without seams. The slicer extrudes a fixed
width, so leaning or steep areas are thinner than in the normal model, and
overhangs get less support. Use `sine` profiles and little or no `fin_lean`
for this mode. It has not been test printed.

## Print notes
- **Material:** PETG.
- **Orientation:** Flat on the bed. No supports.
- **Slicer:** 0.2 mm layers, 0.4 mm nozzle, 0.45 mm line width.
- **Wall generator:** Use **Arachne** when the walls lean (`fin_lean` not 0, as
  in the defaults). It follows the changing outline width.
- **Overhang:** The `round` profile is much steeper than `sine` near the top and
  bottom. Lower `middle_width` if the wall droops.

## License
[CC-BY-4.0](../../LICENSE)
