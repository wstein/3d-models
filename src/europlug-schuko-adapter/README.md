# Europlug-Schuko Adapter

Parametric stabilizing adapter that mechanically guides and holds a flat
Europlug (2.5 A) in a Schuko socket recess.

> **Safety notice:** Purely a mechanical aid, **not a certified electrical
> adapter**. Europlug is limited to 2.5 A. Do not use for high loads or for
> continuous operation with heat build-up. Use at your own risk. Print in
> PETG, ABS or ASA. No PLA under load.

![Preview of the Europlug-Schuko adapter](../../docs/europlug-schuko-adapter/preview.png)

## Files
| File | Purpose |
| --- | --- |
| [`europlug-schuko-adapter.scad`](europlug-schuko-adapter.scad) | Parametric OpenSCAD model |
| [`europlug-schuko-adapter.json`](europlug-schuko-adapter.json) | Customizer presets |

## Variants (presets)
| Preset | Description | Changed values |
| --- | --- | --- |
| `Full insert` | Full height (default) | – |
| `10mm Collar` | Flat variant (collar), 10 mm high | `adapter_height = 10`, `opening_z_offset = -0.2` |

CI exports every preset as its own STL to `builds/europlug-schuko-adapter/`.
The file name is the model name plus the preset name in hyphen-case:

- `europlug-schuko-adapter.stl` – default values
- `europlug-schuko-adapter-full-insert.stl`
- `europlug-schuko-adapter-10mm-collar.stl`

To add a new variant, create another preset in the `.json`; the preset name
determines the suffix.

The STL files can be inspected in 3D directly on GitHub: see
[`builds/europlug-schuko-adapter/`](../../builds/europlug-schuko-adapter/).

## Print notes
- **Material:** PETG, ABS or ASA (PA if needed). **No PLA** under load or heat:
  it softens and deforms.
- **Orientation:** Print on the bottom face with the plug axis vertical.
  No supports needed.
- **Walls/infill:** at least 4 perimeters or 2 mm wall thickness, infill 50 %
  or more; the thin webs and the rim carry the load.
- **Layer height:** 0.2 mm; 0.12–0.16 mm for dimensionally accurate openings.
- **Post-processing:** Check the fit before use and carefully remove burrs at
  the Europlug opening.

## Parameter tips
All values are in mm or degrees. Dimensions come from the default preset;
compensate for printer tolerance (typically ±0.1–0.2 mm) via the parameters.

| Group | Parameter | Effect / tip |
| --- | --- | --- |
| Schuko / outer fit | `outer_diameter` | Outer diameter pressed into the Schuko recess. Too tight: reduce by 0.1–0.3. |
| | `adapter_height` | Total height (10–20). 10 = collar, 18 = default. |
| | `side_notch_width` | Width of the side guiding notches. |
| | `side_notch_position` | Position of the notches; adjust to match the Schuko earthing clips. |
| | `body_width` | Width of the body around the Europlug opening. |
| | `cross_bar_height` | Height of the horizontal bar of the body cross (default 5 mm, step 0.1). |
| Europlug opening | `euro_height` | Height of the opening; increase slightly if the plug fits too tightly. |
| | `euro_chamfer_size`, `euro_chamfer_angle` | Shape of the 45° side chamfers of the opening. |
| | `opening_z_offset` | Z offset of the opening. `> 0` leaves a thin bottom lip, `< 0` opens it all the way through. |
| | `opening_rounding` | Rounding of the opening edges. |
| Pins | `pin_spacing` | Center distance of the contact pins (Europlug: 19 mm). |
| | `pin_hole_diameter` | Diameter of the pin holes (default 6.0 mm); adjust for shrinkage/over-extrusion. |
| Outer shape | `outer_rounding_1..3` | Three successive offsets for rounded outer edges. |
| Advanced | `$fn` | Circle resolution; 64 is sufficient for printing. |

## Usage
```bash
./scripts/openscad.sh -o builds/europlug-schuko-adapter/europlug-schuko-adapter-10mm-collar.stl \
  -p src/europlug-schuko-adapter/europlug-schuko-adapter.json \
  -P "10mm Collar" \
  src/europlug-schuko-adapter/europlug-schuko-adapter.scad
```
More Customizer notes are in the [main README](../../README.md#usage).

## License
[CC-BY-4.0](../../LICENSE)
