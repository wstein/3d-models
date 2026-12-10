#!/usr/bin/env bash
# Export every star-fridget mesh into builds/star-fridget/.
# The assembly and the solid parts match the names CI publishes.
# The layer slabs are only for a manual filament change at home.
set -euo pipefail

root=$(cd "$(dirname "$0")/../.." && pwd)
cd "$root"

scad=src/star-fridget/star-fridget.scad
out=builds/star-fridget
mkdir -p "$out"

parts=(
  all
  star
  infill
  handle
  ball
  star_first_layer
  star_lower
  star_upper
  star_last_layer
  infill_first_layer
  infill_lower
  infill_upper
  infill_last_layer
)

for part in "${parts[@]}"; do
  slug=${part//_/-}
  if [ "$part" = all ]; then
    dest=$out/star-fridget.stl
  else
    dest=$out/star-fridget-part-$slug.stl
  fi
  echo "Exporting $part -> $dest"
  ./scripts/openscad.sh -D "render_part=\"$part\"" -o "$dest" "$scad"
done
