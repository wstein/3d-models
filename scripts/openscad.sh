#!/usr/bin/env bash
# Render with OpenSCAD.
# whr-up's OpenSCAD image has the binary on PATH, so that one is used.
# A runner without it (GitHub-hosted Ubuntu) falls back to
# `docker run openscad/openscad`. Set OPENSCAD_IMAGE to pin the tag,
# or OPENSCAD_FORCE_DOCKER=1 to skip the local binary.
# Paths are relative to the working directory. In Docker they must be
# relative to the repository root, which is what gets mounted.
# PNG output uses xvfb-run when that wrapper exists.
set -euo pipefail

image=${OPENSCAD_IMAGE:-openscad/openscad:latest}
root=$(cd "$(dirname "$0")/.." && pwd)

needs_display=0
for arg in "$@"; do
  case $arg in
    *.png | *.PNG) needs_display=1 ;;
  esac
done

if [ "${OPENSCAD_FORCE_DOCKER:-}" != 1 ] && command -v openscad >/dev/null 2>&1; then
  if [ "$needs_display" = 1 ] && command -v xvfb-run >/dev/null 2>&1; then
    exec xvfb-run -a openscad "$@"
  fi
  exec openscad "$@"
fi

if ! command -v docker >/dev/null 2>&1; then
  echo "openscad: need openscad on PATH, or docker to run ${image}" >&2
  exit 127
fi

cmd=(openscad)
if [ "$needs_display" = 1 ]; then
  cmd=(xvfb-run -a openscad)
fi

cd "$root"
exec docker run --rm --init \
  -v "$root":/openscad \
  -w /openscad \
  -u "$(id -u):$(id -g)" \
  "$image" \
  "${cmd[@]}" "$@"
