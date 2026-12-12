# Flex Bracelet

A parametric fidget bracelet made of one closed band of U-shaped springs. It
stretches over the hand, relaxes on the wrist, and can be squeezed and twisted.

> Print in PETG; PLA is likely to crack. This is a toy, not jewelry rated for
> skin contact or load. Take it off if it pinches or leaves marks, and keep it
> away from small children. It has not been test printed yet.

## Variants (presets)
| Preset | Wrist / hand circumference | Waves |
| --- | --- | --- |
| `Small` | 155 / 195 mm | 33 |
| Default (medium) | 170 / 210 mm | 36 |
| `Large` | 185 / 225 mm | 39 |

## Parameters
| Parameter | Effect |
| --- | --- |
| `wrist_circumference` | Inner size at rest. |
| `hand_circumference` | Size it has to stretch to. |
| `wave_count` | More springs mean less bending in each one. |
| `wave_depth` | Deeper springs stretch more easily and widen the band. |
| `wall_width` | Thinner is softer. Keep it a multiple of your line width. |
| `band_height` | Height of the band. |
| `edge_relief` | Slightly narrows the first and last 0.2 mm. |

OpenSCAD prints the estimated strain to the console. It is a rough figure;
above 4 % the model adds a warning.

## Test segment
`render_part = "coupon"` (published as `flex-bracelet-part-coupon.stl`) is six
springs between two tabs. For the default size, pull it about 7 mm longer
several times. If it cracks or stays stretched, change the material or raise
`wave_depth`.

## Print notes
- **Material:** PETG.
- **Orientation:** Flat on the bed. No supports.
- **Slicer:** 0.2 mm layers, two 0.42 mm lines for the wall. Check in the
  preview that the wall is continuous.

## License
[CC-BY-4.0](../../LICENSE)
