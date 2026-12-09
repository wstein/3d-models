# 3D-Print Sammlung

Parametrische OpenSCAD-Modelle, ein Ordner pro Druck. Alle Modelle sind
frei anpassbar (OpenSCAD Customizer) und stehen unter der Lizenz
[CC-BY-4.0](LICENSE).

> **Hinweis:** Die Modelle sind rein mechanische Hilfsmittel und keine
> zertifizierten elektrischen Adapter.

## Modelle
| Modell | Beschreibung |
| --- | --- |
| [`europlug-schuko-adapter`](src/europlug-schuko-adapter/) | Mechanischer Stabilisierungs-Adapter für Europlug in Schuko-Steckdosen |

## Struktur
- `src/` – Quellcode (.scad) und Customizer-Presets (.json)
- `builds/` – exportierte STL/3MF
- `libraries/` – BOSL2 o.ä. als git submodule
- `docs/` – Fotos und Notizen
- `.github/workflows/` – Auto-Render via GitHub Actions

## Nutzung

Benennung: alle Dateien und Ordner in **hyphen-case**
(z. B. `europlug-schuko-adapter.scad`).

### Voraussetzungen
- [OpenSCAD](https://openscad.org/) 2021.01 oder neuer
  (Customizer ist ab 2021.01 enthalten)
- Optional: Git-Submodule für Bibliotheken (`git submodule update --init`)

### Im Customizer anpassen
1. Repository klonen: `git clone https://github.com/wstein/3d-models.git`
2. `.scad`-Datei in OpenSCAD öffnen, z. B.
   `src/europlug-schuko-adapter/europlug-schuko-adapter.scad`
3. *Fenster → Customizer* aktivieren.
4. Parameter anpassen oder ein Preset aus dem Dropdown wählen
   (Presets liegen in der gleichnamigen `.json`-Datei).
5. Mit *F6* rendern und per *Datei → Export → STL/3MF* speichern.

### Per Kommandozeile exportieren
```bash
# Mit Standardwerten
openscad -o builds/europlug-schuko-adapter.stl \
  src/europlug-schuko-adapter/europlug-schuko-adapter.scad

# Mit Preset aus der JSON-Datei
openscad -o builds/europlug-schuko-adapter-10mm-collar.stl \
  -p src/europlug-schuko-adapter/europlug-schuko-adapter.json \
  -P "10mm Collar" \
  src/europlug-schuko-adapter/europlug-schuko-adapter.scad

# Einzelnen Parameter überschreiben
openscad -o builds/test.stl -D adapter_height=12 \
  src/europlug-schuko-adapter/europlug-schuko-adapter.scad
```

### Druckempfehlungen
- Material: **PETG, ABS oder ASA**. **Kein PLA** bei Belastung/Wärme.
- Wärmebeständiges Filament verwenden; Details in der README des Modells.

## Mitmachen
Siehe [CONTRIBUTING.md](CONTRIBUTING.md) und den
[Code of Conduct](CODE_OF_CONDUCT.md).

## Lizenz
[CC-BY-4.0](LICENSE) – Namensnennung erforderlich.
