# Star Fridget

A parametric star fridge magnet: nested star rings around a solid center,
with a handle and a ball on top.

> Print in PLA or PETG. The star and the center share a height, so color
> them from the part meshes. This is a decoration, not a load-bearing part.

![Preview of star-fridget](../../docs/star-fridget/preview.png)

## Files
| File | Purpose |
| --- | --- |
| [`star-fridget.scad`](star-fridget.scad) | Parametric OpenSCAD model |
| [`star-fridget.json`](star-fridget.json) | Size presets |
| [`star-fridget.parts.json`](star-fridget.parts.json) | Solid meshes CI exports beside each preset |
| [`ws-signature.svg`](ws-signature.svg) | Optional mark cut into the bottom face |
| [`render-parts.sh`](render-parts.sh) | Local export of the assembly, the solid parts, and the color slabs |

## Variants (presets)
| Preset | Description | Changed values |
| --- | --- | --- |
| Default | Large star, 140 mm across | – |
| `Fridge` | Fridge-sized star, 51 mm across and 6 mm thick | `outermost_ring_radius = 25.5`, `innermost_ring_radius = 8`, `inter_ring_radial_distance = 2.5`, `ring_vertical_thickness = 6`, `handle_height = 14`, `handle_radius = 2.4` |

CI exports every preset as its own STL to `builds/star-fridget/`.

- `star-fridget.stl` – default values
- `star-fridget-fridge.stl`

## Parts
The star and the infill occupy the same heights, so a slicer cannot separate
them by a filament change at a layer. CI writes these meshes next to each
variant. The page lists them as downloads; the viewer keeps showing the
assembled magnet.

- `star-fridget-part-star.stl`
- `star-fridget-part-infill.stl`
- `star-fridget-part-handle.stl`
- `star-fridget-part-ball.stl`

A preset adds its slug in front of `part`, for example
`star-fridget-fridge-part-star.stl`.

`render-parts.sh` writes those same files and also the 0.2 mm slabs
(`part-star-first-layer`, `part-star-lower`, `part-star-upper`,
`part-star-last-layer`, and the matching infill slabs). The slabs follow
`layer_thickness` and are not published. At most 48 rings are built, so a
huge outer radius with a tiny gap does not stall the render.

## Parameter tips
All values are in mm. The default preset is the large star.

| Group | Parameter | Effect / tip |
| --- | --- | --- |
| Star | `num_star_tips` | Points on every ring (3–24). |
| | `star_tip_pointiness` | Inner radius divided by outer radius. Lower is sharper. |
| Rings | `ring_wall_width` | Wall thickness. Keep it under the inner radius. |
| | `ring_inner_taper_reduction` | How far the top of each ring shrinks inward. |
| | `ring_vertical_thickness` | Height of the rings. |
| | `innermost_ring_radius`, `inter_ring_radial_distance`, `outermost_ring_radius` | Size and spacing. The ring count is clamped at 48. |
| Handle | `handle_radius`, `handle_height` | Star handle. `handle_height` is measured from the bed and must clear the top of the rings. |
| Signature | `enable_signature` | Cuts `ws-signature.svg` into the bottom face. Off by default. |
| | `signature_size`, `signature_offset_x`, `signature_offset_y` | Size and position of that mark. |
| Advanced | `enable_drainage` | Cone through the bottom of the center. The rings are not cut. |
| | `render_part` | Which mesh to export. Leave it on `all` for the assembled magnet. |
| | `layer_thickness` | Thickness of the local color slabs. |

## Print notes
- **Material:** PLA or PETG.
- **Orientation:** Bottom face on the bed, handle pointing up. No supports.
- **Colors:** Open `star-fridget.3mf` from the site: it holds the star, infill,
  handle and ball as separate parts, so assign a filament to each. Bambu Studio
  says the file is not from Bambu Lab and loads geometry and color only; that
  is expected. The slabs from `render-parts.sh` are the alternative when the whole magnet is one color per height band.
- **Signature:** Turn on `enable_signature` for a shallow mark in the first layer.

## Usage
```bash
./scripts/openscad.sh -o builds/star-fridget/star-fridget-fridge.stl \
  -p src/star-fridget/star-fridget.json \
  -P Fridge \
  src/star-fridget/star-fridget.scad

./src/star-fridget/render-parts.sh
```

`scripts/openscad.sh` uses OpenSCAD from `PATH` when the whr image
provides it, and `openscad/openscad:latest` through Docker otherwise.
Paths are relative to the repository root.

## License
[CC-BY-4.0](../../LICENSE)
