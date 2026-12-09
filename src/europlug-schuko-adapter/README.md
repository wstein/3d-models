# Europlug-Schuko Adapter

Parametrischer Stabilisierungs-Adapter, der einen flachen Europlug (2,5 A)
in einer Schuko-Steckdosenmulde mechanisch führt und festhält.

> **Sicherheitshinweis:** Rein mechanisches Hilfsmittel, **kein zertifizierter
> elektrischer Adapter**. Europlug max. 2,5 A. Nicht für hohe Last oder
> Dauerbetrieb mit Wärmeentwicklung verwenden. Nutzung auf eigene Gefahr.

## Dateien
| Datei | Zweck |
| --- | --- |
| [`europlug-schuko-adapter.scad`](europlug-schuko-adapter.scad) | Parametrisches OpenSCAD-Modell |
| [`europlug-schuko-adapter.json`](europlug-schuko-adapter.json) | Customizer-Presets |

## Varianten (Presets)
| Preset | Beschreibung | Abweichende Werte |
| --- | --- | --- |
| `Full insert` | Volle Bauhöhe (Standard) | – |
| `10mm Collar` | Flache Variante (Kragen), 10 mm hoch | `adapter_height = 10`, `opening_z_offset = -0.2` |

Die CI exportiert jedes Preset als eigene STL nach `builds/europlug-schuko-adapter/`.
Der Dateiname ergibt sich aus Modellname und Preset-Name in hyphen-case:

- `europlug-schuko-adapter.stl` – Standardwerte
- `europlug-schuko-adapter-full-insert.stl`
- `europlug-schuko-adapter-10mm-collar.stl`

Neue Varianten als weiteres Preset in der `.json` anlegen; der Preset-Name
bestimmt das Suffix.

## Druckhinweise
- **Material:** PETG, ABS oder ASA (ggf. PA). **Kein PLA** bei Belastung oder
  Wärme – es erweicht und verformt sich.
- **Ausrichtung:** Auf der Unterseite (Stirnfläche) drucken, die Steckerachse
  steht senkrecht. Keine Stützen nötig.
- **Wände/Füllung:** mind. 4 Perimeter bzw. 2 mm Wandstärke, Füllung 50 % oder
  mehr; die dünnen Stege und der Rand tragen die Last.
- **Schichthöhe:** 0,2 mm; für maßhaltige Öffnungen 0,12–0,16 mm.
- **Nachbearbeitung:** Passung vor dem Einsatz prüfen, Grate an der
  Europlug-Öffnung vorsichtig entfernen.

## Parameter-Tipps
Alle Werte in mm bzw. Grad. Maße stammen aus dem Standard-Preset; Druckertoleranz
(typisch ±0,1–0,2 mm) bei Bedarf über die Parameter ausgleichen.

| Gruppe | Parameter | Wirkung / Tipp |
| --- | --- | --- |
| Schuko / Außenpassung | `outer_diameter` | Außendurchmesser, der in die Schuko-Mulde gepresst wird. Zu fest: 0,1–0,3 verkleinern. |
| | `adapter_height` | Gesamthöhe (10–20). 10 = Kragen, 18 = Standard. |
| | `side_notch_width` | Breite der seitlichen Führungskerben. |
| | `side_notch_position` | Lage der Kerben; passend zu den Schuko-Erdungsklammern einstellen. |
| | `body_width` | Breite des Körpers um die Europlug-Öffnung. |
| Europlug-Öffnung | `euro_height` | Höhe der Öffnung; bei strammem Stecker leicht erhöhen. |
| | `euro_chamfer_size`, `euro_chamfer_angle` | Form der 45°-Seitenschrägen der Öffnung. |
| | `opening_z_offset` | Versatz der Öffnung in Z. `> 0` lässt einen dünnen Boden stehen, `< 0` öffnet durchgehend. |
| | `opening_rounding` | Verrundung der Öffnungskanten. |
| Pins | `pin_spacing` | Achsabstand der Kontaktstifte (Europlug: 19 mm). |
| | `pin_hole_diameter` | Durchmesser der Stiftlöcher; bei Schrumpf/Überextrusion anpassen. |
| Außenform | `outer_rounding_1..3` | Drei aufeinander folgende Offsets für verrundete Außenkanten. |
| Erweitert | `$fn` | Kreisauflösung; 64 reicht für den Druck. |

## Verwendung
```bash
openscad -o builds/europlug-schuko-adapter-10mm-collar.stl \
  -p src/europlug-schuko-adapter/europlug-schuko-adapter.json \
  -P "10mm Collar" \
  src/europlug-schuko-adapter/europlug-schuko-adapter.scad
```
Weitere Hinweise zum Customizer stehen in der [Haupt-README](../../README.md#nutzung).

## Lizenz
[CC-BY-4.0](../../LICENSE)
