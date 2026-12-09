#!/usr/bin/env bash
# Collects models, STLs and preview images into the Hugo site (site/).
# Reads: src/*/*.scad (+ .json presets), builds/<model>/*.stl, previews/<model>/*.png
# Writes: site/data/models.json, site/static/stl/, site/static/previews/ (generated, git-ignored)
set -euo pipefail
cd "$(dirname "$0")/.."

rm -rf site/static/stl site/static/previews
mkdir -p site/data site/static/stl site/static/previews

slugify() { echo "$1" | tr '[:upper:]' '[:lower:]' | tr -cs 'a-z0-9' '-' | sed 's/^-//;s/-$//'; }

models='[]'
for scad in src/*/*.scad; do
  name=$(basename "$scad" .scad)
  json="${scad%.scad}.json"
  readme="$(dirname "$scad")/README.md"

  # First paragraph after the heading of the model README
  desc=""
  if [ -f "$readme" ]; then
    desc=$(awk 'NR>1 && /^$/ {if (p) exit; next} NR>1 && !/^[#>|!]/ {p=1; printf "%s ", $0}' "$readme" | sed 's/ *$//')
  fi

  variants=$(jq -n '[{label:"Default", slug:""}]')
  if [ -f "$json" ]; then
    while IFS= read -r preset; do
      variants=$(jq --arg l "$preset" --arg s "$(slugify "$preset")" '. + [{label:$l, slug:$s}]' <<<"$variants")
    done < <(jq -r '.parameterSets | keys[]' "$json")
  fi

  mkdir -p "site/static/stl/$name" "site/static/previews/$name"
  out='[]'
  while IFS= read -r v; do
    slug=$(jq -r .slug <<<"$v")
    base="$name${slug:+-$slug}"
    stl="builds/$name/$base.stl"
    [ -f "$stl" ] || { echo "skip missing $stl" >&2; continue; }
    cp "$stl" "site/static/stl/$name/"
    png=""
    if [ -f "previews/$name/$base.png" ]; then
      cp "previews/$name/$base.png" "site/static/previews/$name/"
      png="$base.png"
    fi
    out=$(jq --argjson v "$v" --arg stl "$base.stl" --arg png "$png" \
      '. + [{label:$v.label, stl:$stl, png:$png}]' <<<"$out")
  done < <(jq -c '.[]' <<<"$variants")

  models=$(jq --arg n "$name" --arg d "$desc" --arg r "src/$(basename "$(dirname "$scad")")" --argjson v "$out" \
    '. + [{name:$n, description:$d, path:$r, variants:$v}]' <<<"$models")
done
echo "$models" > site/data/models.json
echo "Wrote site/data/models.json:" >&2
jq -c '.[]|{name,variants:(.variants|length)}' site/data/models.json >&2
