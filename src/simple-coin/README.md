# Simple Coin

A two-part coin: a cup, closed by a lid whose plug fills the cavity. Both
visible faces print against the bed, so they get the same finish. The faces
carry a recessed character and a circle of dots in a second color, and a
ring in a third.

> Not test printed yet. The part is small: keep it away from young children.

![Preview of simple-coin](../../docs/simple-coin/preview.png)

## Files
| File | Purpose |
| --- | --- |
| [`simple-coin.scad`](simple-coin.scad) | Parametric OpenSCAD model |
| [`simple-coin.parts.json`](simple-coin.parts.json) | Color parts CI exports |

Assembled, the coin is 25.7 mm across and 2.0 mm thick.

## Parameter tips
All values are in mm.

| Parameter | Effect / tip |
| --- | --- |
| `part` | Cup, lid, or both side by side. |
| `render_part` | Which color to export. Leave it on `all` for the whole model. |
| `coin_diameter`, `cup_height`, `lid_thickness` | Coin size. |
| `floor_thickness` | Cup floor. Keep it above `engrave_depth`. |
| `line_width`, `walls` | Cup wall thickness. Match the slicer's line width. |
| `plug_clearance`, `plug_depth_clearance` | Gap per side and at the plug end; 0 and 0.2 by default. If the lid is tight, try 0.1 per side. |
| `edge_chamfer` | Edge break on both faces, against elephant foot. |
| `heads_text`, `tails_text`, `text_size`, `text_font` | Characters on the faces. |
| `dot_count`, `dot_diameter`, `dot_radius` | Dots around each face; a count of `0` removes them. |
| `ring_width`, `ring_radius` | Ring in the third color; a width of `0` removes it. |
| `engrave_depth` | Depth of the letters, dots and ring; `0` gives blank faces. |

## Print notes
For a 0.4 mm nozzle and 0.2 mm layers.

- **Settings:** The cavity is part of the model, so a standard profile works.
  Use 2 walls or more.
- **Orientation:** Both with the face on the bed. No supports.
- **Color depth:** In Bambu Studio set *Bottom paint penetration layers* to 2
  (the default is 3). That matches the 0.4 mm recess at 0.2 mm layers.
- **Colors:** Open `simple-coin.3mf` from the site and assign a filament to
  each of the three parts, `Coin`, `Inlay` and `Ring`. For fewer colors, give
  parts the same filament. Three colors share the first two layers, so they
  need an AMS or a similar multi-material unit.
  Bambu Studio says the file is not from Bambu Lab and loads geometry and
  color only; that is expected.

## Usage
```bash
./scripts/openscad.sh -o builds/simple-coin/simple-coin-cup.stl \
  -D 'part="cup"' src/simple-coin/simple-coin.scad
```

## License
[CC-BY-4.0](../../LICENSE)
