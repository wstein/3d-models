# Contributing

Thanks for your interest in improving this collection of parametric
OpenSCAD models! Contributions of new models, fixes and documentation are
welcome. By contributing you agree that your work is released under the
[CC-BY-4.0](LICENSE) license.

Please read the [Code of Conduct](CODE_OF_CONDUCT.md) first.

## Naming convention

All files and folders use **hyphen-case**: lowercase letters, digits and
hyphens only. No spaces, underscores or capital letters.

| Good                         | Bad                          |
| ---------------------------- | ---------------------------- |
| `europlug-schuko-adapter/`   | `Europlug_Schuko_Adapter/`   |
| `europlug-schuko-adapter.scad` | `EuroplugSchukoAdapter.scad` |

## Adding a new model

1. Fork the repository and create a branch, e.g. `feat/my-new-model`.
2. Create a folder `src/<model-name>/` containing:
   - `<model-name>.scad` – the parametric source.
   - `<model-name>.json` – Customizer presets (parameter sets).
   - `<model-name>.parts.json` – optional extra meshes. Each entry is
     `{"id","label"}`. CI sets `render_part` to `id` and writes
     `builds/<model>/<model>-part-<id>.stl` beside every preset. The site
     links those files as downloads and does not put them in the variant
     switcher. CI renders a 3MF beside every STL for the site; do not commit
     those. If the parts make up the whole model, add `"combine_3mf": true`:
     the model's 3MF then holds them as separate parts. A hand-saved slicer
     project named `<model>-<id>.3mf` can be committed and is linked beside
     that part. Preset names must not slugify to `part` or to `part-<id>`.
   - `README.md` – description, parameters, print settings, safety notes.
     The site turns it into the model's page, without the `## Files` and
     `## Usage` sections. Links to other repository files show as plain text.
3. Optionally add exported files to `builds/<model-name>/`
   (`<model-name>-<preset>.stl` or `.3mf`) and photos to
   `docs/<model-name>/`. CI renders every preset on each pull request; you
   can take the STLs from the `stl-builds` artifact of the workflow run.
4. Add the model to the list in the main [README](README.md).
5. Open a pull request.

### Expected layout

```
src/my-new-model/
├── my-new-model.scad
├── my-new-model.json
├── my-new-model.parts.json   # optional
└── README.md
builds/my-new-model/          # optional, exported STL/3MF
docs/my-new-model/            # optional, photos and notes
```

### `.scad` guidelines

- Start with a comment header: purpose, author, license, usage notes.
- Make the model parametric and expose parameters through the
  [Customizer](https://en.wikibooks.org/wiki/OpenSCAD_User_Manual/Customizer)
  (`/* [Group] */` sections, `// [min:step:max]` hints, short comments).
- Use `snake_case` for variable and module names.
- The file must render without errors and warnings in a current stable
  OpenSCAD release.
- Pin external libraries (e.g. BOSL2) as git submodules in `libraries/`.

### README for each model

Include what the model is, key parameters, recommended material and print
settings, and **safety notes**. Models for mains-voltage related use are
mechanical aids only and are not certified electrical products. Recommend
heat-resistant filament (PETG, ABS, ASA) and warn against PLA under load.

## Commit messages

We use [Conventional Commits](https://www.conventionalcommits.org/):
`feat:`, `fix:`, `docs:`, `chore:`, `ci:`, `refactor:`. Keep commits small
and focused; pull requests are merged without squashing.

## Pull requests

- Fill in the pull request template.
- Describe what changed and why; add a render or photo where useful.
- Make sure all file names follow the naming convention.
- The `render` and `Build site (Hugo)` checks must pass; `main` is protected.
