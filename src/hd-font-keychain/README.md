# HD Font Keychain

A customizable multiline name tag or keychain with a choice of fonts, an
outline, a border and a lug hole.

> Small parts can be a choking hazard: keep them away from young children.

![Preview of hd-font-keychain](../../docs/hd-font-keychain/preview.png)

## Files
| File | Purpose |
| --- | --- |
| [`hd-font-keychain.scad`](hd-font-keychain.scad) | Parametric OpenSCAD model |

## Parameter tips
| Parameter | Effect / tip |
| --- | --- |
| `line1` … `line5` | The text. Left empty, the tag shows the font name. |
| `font_name`, `font_and_style` | The font must be installed where the model is rendered, or a substitute is used. |
| `quality` | `draft` renders several times faster; export with `fine`. |
| `bar_style`, `lug_style` | Surround the text or use a simple bar; shape of the lug. |
| `export_extruder` | Export one mesh per extruder for multi-color prints. |

## Print notes
- **Orientation:** Flat on the bed, text up. No supports.
- **Small fonts** are hard to print.

## Usage
```bash
./scripts/openscad.sh -o builds/hd-font-keychain/hd-font-keychain.stl \
  -D 'line1="Name"' src/hd-font-keychain/hd-font-keychain.scad
```

## License
[CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/), unlike the
other models in this repository.
