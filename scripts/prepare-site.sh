#!/usr/bin/env bash
# Collects models, STLs, 3MFs, preview images and READMEs into the Hugo site (site/).
# Reads: src/*/*.scad (+ .json presets, optional .parts.json),
#        builds/<model>/*.stl and *.3mf, previews/<model>/*.png
#        A hand-saved slicer project builds/<model>/<model>-<part id>.3mf is
#        linked beside that part.
# Writes: site/data/models.json, site/content/models/ (one page per README),
#         site/static/stl/, site/static/previews/, site/static/docs/
#         (all generated, git-ignored)
set -euo pipefail
cd "$(dirname "$0")/.."

rm -rf site/static/stl site/static/previews site/static/docs site/content/models
mkdir -p site/data site/static/stl site/static/previews site/content/models

slugify() { echo "$1" | tr '[:upper:]' '[:lower:]' | tr -cs 'a-z0-9' '-' | sed 's/^-//;s/-$//'; }

# Copy an optional download into the site and print its name, or nothing.
copy_optional() {
  [ -f "$1" ] || return 0
  cp "$1" "$2/"
  basename "$1"
}

models='[]'
for scad in src/*/*.scad; do
  name=$(basename "$scad" .scad)
  json="${scad%.scad}.json"
  parts_json="${scad%.scad}.parts.json"
  readme="$(dirname "$scad")/README.md"

  # First paragraph after the heading, and the first blockquote (print / safety note).
  desc=""
  note=""
  if [ -f "$readme" ]; then
    desc=$(awk 'NR>1 && /^$/ {if (p) exit; next} NR>1 && !/^[#>|!]/ {p=1; printf "%s ", $0}' "$readme" | sed 's/ *$//')
    note=$(awk '
      /^>/ {
        sub(/^>[[:space:]]?/, "")
        gsub(/\*\*/, "")
        note = (note ? note " " : "") $0
        seen = 1
        next
      }
      seen { exit }
      END { printf "%s", note }
    ' "$readme")
  fi


  # The model's page is its README, without the repository-only sections.
  page=false
  if [ -f "$readme" ]; then
    page=true
    [ -d "docs/$name" ] && mkdir -p site/static/docs && cp -r "docs/$name" site/static/docs/
    {
      jq -n --arg t "$(sed -n '1s/^# //p' "$readme")" --arg n "$name" --arg d "src/$(basename "$(dirname "$scad")")" \
        '{title:$t, url:"\($n)/", name:$n, dir:$d}'
      echo
      awk 'NR==1 && /^# / {next}
           /^```/ {fence=!fence}
           !fence && /^## / {skip = ($0=="## Files" || $0=="## Usage")}
           !skip' "$readme"
    } > "site/content/models/$name.md"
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
    mf=$(copy_optional "builds/$name/$base.3mf" "site/static/stl/$name")
    png=""
    if [ -f "previews/$name/$base.png" ]; then
      cp "previews/$name/$base.png" "site/static/previews/$name/"
      png="$base.png"
    fi
    parts='[]'
    if [ -f "$parts_json" ]; then
      while IFS= read -r part; do
        pid=$(jq -r '.id' <<<"$part")
        plabel=$(jq -r '.label' <<<"$part")
        pfile="$base-part-$pid.stl"
        if [ -f "builds/$name/$pfile" ]; then
          cp "builds/$name/$pfile" "site/static/stl/$name/"
          pmf=$(copy_optional "builds/$name/$base-part-$pid.3mf" "site/static/stl/$name")
          project=$(copy_optional "builds/$name/$base-$pid.3mf" "site/static/stl/$name")
          parts=$(jq --arg l "$plabel" --arg s "$pfile" --arg m "$pmf" --arg pr "$project" \
            '. + [{label:$l, stl:$s, mf:$m, project:$pr}]' <<<"$parts")
        else
          echo "skip missing builds/$name/$pfile" >&2
        fi
      done < <(jq -c '.parts[]' "$parts_json")
    fi
    out=$(jq --argjson v "$v" --arg stl "$base.stl" --arg png "$png" --arg mf "$mf" --argjson parts "$parts" \
      '. + [{label:$v.label, stl:$stl, mf:$mf, png:$png, parts:$parts}]' <<<"$out")
  done < <(jq -c '.[]' <<<"$variants")

  models=$(jq --arg n "$name" --arg d "$desc" --arg note "$note" --arg r "src/$(basename "$(dirname "$scad")")" --argjson v "$out" --argjson page "$page" \
    '. + [{name:$n, description:$d, note:$note, path:$r, page:$page, variants:$v}]' <<<"$models")
done
echo "$models" > site/data/models.json
echo "Wrote site/data/models.json:" >&2
jq -c '.[]|{name,variants:(.variants|length)}' site/data/models.json >&2
