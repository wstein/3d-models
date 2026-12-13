# Simple Coin

A two-part coin: a cup, closed by a lid whose plug fills the cavity. Both
visible faces print against the bed, so they get the same finish. The faces
carry a recessed letter for heads and tails, filled with a second color.

> Not test printed yet. The part is small: keep it away from young children.

![Preview of simple-coin](../../docs/simple-coin/preview.png)

## Files
| File | Purpose |
| --- | --- |
| [`simple-coin.scad`](simple-coin.scad) | Parametric OpenSCAD model |

Assembled, the coin is 25.7 mm across and 2.0 mm thick.

## Parameter tips
All values are in mm.

| Parameter | Effect / tip |
| --- | --- |
| `part` | Cup, lid, or both side by side. |
| `body` | For two colors, export `coin` and `inlay` of the same part. |
| `coin_diameter`, `cup_height`, `lid_thickness` | Coin size. |
| `floor_thickness` | Cup floor. Keep it above `engrave_depth`. |
| `line_width`, `walls` | Cup wall thickness. Match the slicer's line width. |
| `plug_clearance`, `plug_depth_clearance` | Zero by default. If the lid is tight, try 0.1 and 0.2. |
| `edge_chamfer` | Edge break on both faces, against elephant foot. |
| `heads_text`, `tails_text`, `text_size`, `text_font` | Letters on the faces. |
| `engrave_depth` | Depth of the letters; `0` gives blank faces. |

## Print notes
For a 0.4 mm nozzle and 0.2 mm layers.

- **Settings:** The cavity is part of the model, so a standard profile works.
  Use 2 walls or more.
- **Orientation:** Both with the face on the bed. No supports.
- **Colors:** Load the `coin` and `inlay` meshes of a part as one object and
  assign a filament to each. For one color, leave out the `inlay` mesh.

## Usage
```bash
./scripts/openscad.sh -o builds/simple-coin/simple-coin-cup.stl \
  -D 'part="cup"' src/simple-coin/simple-coin.scad
```

## License
[CC-BY-4.0](../../LICENSE)
