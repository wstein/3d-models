# Tube Squeezer

A slide-on squeezer for toothpaste and other tubes: two rigid jaws with one
faceted cross section that runs around both ends.

> Print in PLA or PETG. Thread the flat end of the tube through the slot and
> slide it toward the cap. The part is small: keep it away from young children.

![Preview of tube-squeezer](../../docs/tube-squeezer/preview.png)

## Files
| File | Purpose |
| --- | --- |
| [`tube-squeezer.scad`](tube-squeezer.scad) | Parametric OpenSCAD model |
| [`tube-squeezer.json`](tube-squeezer.json) | Presets |
| [`tube-squeezer.parts.json`](tube-squeezer.parts.json) | Color parts CI exports beside each preset |

## Variants (presets)
| Preset | Description | Changed values |
| --- | --- | --- |
| Default | Straight jaws, the same gap over the whole length | – |
| `Camber` | Jaws closer in the middle, against bowing under load | `jaw_camber = 0.3` |

The default is 67.3 × 13.3 × 8.3 mm. The design has been test printed.

## Parameter tips
All values are in mm.

| Parameter | Effect / tip |
| --- | --- |
| `slot_length` | Distance between the eye centers. Match the width of the flat tube. |
| `slot_gap` | Gap between the jaws. A smaller gap squeezes harder and slides less easily. |
| `jaw_camber` | Narrows the gap toward the middle. At least 0.2 mm of gap must remain. |
| `facet_spacing`, `facet_diameter` | Width and height of the jaws. Wider jaws are stiffer. |
| `eye_diameter`, `slot_lead_in` | Round relief at the slot ends and the funnel into it. |
| `edge_chamfer` | Edge break around the eyes. |
| `color_layers`, `layer_height` | Height of the bottom and top color. Match the slicer's layer height. |
| `render_part` | Which color to export. Leave it on `all` for the whole model. |

## Print notes
- **Orientation:** Flat on the bed, slot vertical. No supports.
- **Adhesion:** The bed contact is narrow; add a brim if it lifts.
- **Colors:** Open `tube-squeezer.3mf` from the site and assign a filament to
  each of the three parts. Bambu Studio says the file is not from Bambu Lab and
  loads geometry and color only; that is expected.

## Usage
```bash
./scripts/openscad.sh -o builds/tube-squeezer/tube-squeezer-camber.stl \
  -p src/tube-squeezer/tube-squeezer.json \
  -P Camber \
  src/tube-squeezer/tube-squeezer.scad
```

## License
[CC-BY-4.0](../../LICENSE)
