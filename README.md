# 3D-Print Collection

Parametric OpenSCAD models, one folder per print. All models are freely
customizable (OpenSCAD Customizer) and released under the
[CC-BY-4.0](LICENSE) license.

**[Browse the models with interactive 3D preview →](https://wstein.github.io/3d-models/)**

> **Note:** See each model for material and safety notes. The europlug
> adapter is a mechanical aid, not a certified electrical product.

## Models
| Preview | Model | Description |
| --- | --- | --- |
| <a href="https://wstein.github.io/3d-models/"><img src="docs/europlug-schuko-adapter/preview.png" alt="Preview of europlug-schuko-adapter" width="160"></a> | [`europlug-schuko-adapter`](https://wstein.github.io/3d-models/) | Mechanical stabilizing adapter for Europlug in Schuko sockets ([source](src/europlug-schuko-adapter/)) |
| <a href="https://wstein.github.io/3d-models/"><img src="docs/star-fridget/preview.png" alt="Preview of star-fridget" width="160"></a> | [`star-fridget`](src/star-fridget/) | Nested star fridge magnet with a handle and a ball ([source](src/star-fridget/)) |
| <a href="https://wstein.github.io/3d-models/"><img src="docs/flex-bracelet/preview.png" alt="Preview of flex-bracelet" width="160"></a> | [`flex-bracelet`](src/flex-bracelet/) | Fidget bracelet made of one closed band of springs ([source](src/flex-bracelet/)) |
| <a href="https://wstein.github.io/3d-models/"><img src="docs/tube-squeezer/preview.png" alt="Preview of tube-squeezer" width="160"></a> | [`tube-squeezer`](src/tube-squeezer/) | Slide-on squeezer for toothpaste and other tubes ([source](src/tube-squeezer/)) |
| <a href="https://wstein.github.io/3d-models/"><img src="docs/simple-coin/preview.png" alt="Preview of simple-coin" width="160"></a> | [`simple-coin`](src/simple-coin/) | Two-part coin with heads and tails ([source](src/simple-coin/)) |
| <a href="https://wstein.github.io/3d-models/"><img src="docs/hd-font-keychain/preview.png" alt="Preview of hd-font-keychain" width="160"></a> | [`hd-font-keychain`](src/hd-font-keychain/) | Multiline name tag or keychain, CC BY-SA 3.0 ([source](src/hd-font-keychain/)) |

## 3D preview
An interactive 3D viewer for all models and presets is published with
GitHub Pages: <https://wstein.github.io/3d-models/>. It is built with
[Hugo](https://gohugo.io/) from the STLs rendered by CI. CI also renders a 3MF of
each mesh for download on that page; those are not committed. STLs committed to
[`builds/`](builds/) are also shown in GitHub's built-in 3D viewer; after
changing a model, copy the fresh STLs from the `stl-builds` artifact of the
CI run into `builds/` and commit them with your pull request.

Each model on that page also links to the
[OpenSCAD Playground](https://openscad.ochafik.com/), a
third-party web app that runs the `.scad` file from `main` with its Customizer.
The site also builds a page per model from its `README.md`.

## Structure
- `src/` – source code (.scad), Customizer presets (.json), and optional part lists (`.parts.json`)
- `builds/` – exported STL/3MF
- `libraries/` – BOSL2 etc. as git submodules
- `docs/` – photos and notes
- `site/` – Hugo site for the GitHub Pages 3D preview (`scripts/prepare-site.sh` feeds it)
- `scripts/openscad.sh` – runs OpenSCAD from `PATH`, or from the official image when it is not installed
- `.github/workflows/` – auto-render via GitHub Actions

## Usage

Naming: all files and folders use **hyphen-case**
(e.g. `europlug-schuko-adapter.scad`).

### Requirements
- [OpenSCAD](https://openscad.org/) 2021.01 or newer on `PATH`.
  [`scripts/openscad.sh`](scripts/openscad.sh) uses that binary.
  The whr OpenSCAD image already provides it. If `openscad` is missing,
  the script runs `openscad/openscad:latest` with Docker.
- Optional: git submodules for libraries (`git submodule update --init`)

### Customize in the Customizer
1. Clone the repository: `git clone https://github.com/wstein/3d-models.git`
2. Open a `.scad` file in OpenSCAD, e.g.
   `src/europlug-schuko-adapter/europlug-schuko-adapter.scad`
3. Enable *Window → Customizer*.
4. Adjust parameters or pick a preset from the dropdown
   (presets live in the `.json` file with the same name).
5. Render with *F6* and save via *File → Export → STL/3MF*.

### Export from the command line
```bash
# With default values
./scripts/openscad.sh -o builds/europlug-schuko-adapter/europlug-schuko-adapter.stl \
  src/europlug-schuko-adapter/europlug-schuko-adapter.scad

# With a preset from the JSON file
./scripts/openscad.sh -o builds/europlug-schuko-adapter/europlug-schuko-adapter-10mm-collar.stl \
  -p src/europlug-schuko-adapter/europlug-schuko-adapter.json \
  -P "10mm Collar" \
  src/europlug-schuko-adapter/europlug-schuko-adapter.scad

# Override a single parameter
./scripts/openscad.sh -o builds/test.stl -D adapter_height=12 \
  src/europlug-schuko-adapter/europlug-schuko-adapter.scad
```

### Print recommendations
- Follow the model's README. The europlug adapter needs PETG, ABS or ASA,
  and PLA is a poor choice there under load or heat. A decorative print
  such as star-fridget can use PLA.

## Contributing
See [CONTRIBUTING.md](CONTRIBUTING.md) and the
[Code of Conduct](CODE_OF_CONDUCT.md).

## License
[CC-BY-4.0](LICENSE) – attribution required.
