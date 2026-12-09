#!/usr/bin/env bash
set -euo pipefail

mkdir -p src builds libraries docs .github/workflows

cat > README.md << 'EOF'
# 3D-Print Sammlung

Parametrische OpenSCAD-Modelle, ein Ordner pro Druck.

## Struktur
- `src/` – Quellcode (.scad) und Customizer-Presets (.json)
- `builds/` – exportierte STL/3MF
- `libraries/` – BOSL2 o.ä. als git submodule
- `docs/` – Fotos und Notizen
- `.github/workflows/` – Auto-Render via GitHub Actions

## Nutzung
EOF

touch src/.gitkeep builds/.gitkeep docs/.gitkeep

echo "Struktur steht. Als Nächstes:"
echo "  git init"
echo "  git add ."
echo "  git commit -m 'Initial structure'"
echo "  gh repo create NAME --private --source=. --push"
