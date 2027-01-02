#!/usr/bin/env bash
# Checks every Palette CLI formula (Formula/palette-cli.rb and Formula/palette-cli@X.Y.rb).
#
# Usage: check-formulae.sh [--download]
#   Static checks, always:
#     - only palette-cli.rb and palette-cli@X.Y.rb live in Formula/
#     - palette-cli@X.Y.rb: class PaletteCliATXY, keg_only :versioned_formula, url on X.Y.*
#     - palette-cli.rb is at least as new as every release-line formula
#   --download: also download each pinned binary once and require a Mach-O arm64
#     file whose sha256 matches every formula pinning that version.
set -euo pipefail

here="$(dirname "${BASH_SOURCE[0]}")"
# shellcheck source=SCRIPTDIR/palette-lib.sh
source "$here/palette-lib.sh"

FORMULA_DIR="${FORMULA_DIR:-Formula}"
download=false
[ "${1:-}" = "--download" ] && download=true

errors=0
fail() { echo "::error file=$1::$2"; errors=$((errors + 1)); }

newest_line=""
for f in "$FORMULA_DIR"/*.rb; do
  base=$(basename "$f" .rb)
  track=$(palette_formula_track "$f")
  version=$(palette_formula_version "$f")
  [ -n "$track" ] || { fail "$f" "only $PALETTE_FORMULA.rb and $PALETTE_FORMULA@X.Y.rb belong in $FORMULA_DIR"; continue; }
  [ -n "$version" ] || { fail "$f" "no palette-cli/vX.Y.Z url found"; continue; }
  echo "$f: $version (track $track)"
  [ "$track" = all ] && continue

  palette_on_track "$version" "$track" || fail "$f" "pins $version, which is not on the $track line"
  class=$(palette_class_name "$base")
  grep -q "^class $class < Formula" "$f" || fail "$f" "class must be $class"
  grep -q '^ *keg_only :versioned_formula' "$f" || fail "$f" "release-line formulae must be keg_only :versioned_formula"
  if [ -z "$newest_line" ] || palette_version_gt "$version" "$newest_line"; then newest_line="$version"; fi
done

main_version=$(palette_formula_version "$FORMULA_DIR/$PALETTE_FORMULA.rb")
if [ -n "$newest_line" ] && palette_version_gt "$newest_line" "$main_version"; then
  fail "$FORMULA_DIR/$PALETTE_FORMULA.rb" "$PALETTE_FORMULA.rb ($main_version) is older than a release line ($newest_line)"
fi

if [ "$download" = true ]; then
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  for version in $(for f in "$FORMULA_DIR"/*.rb; do palette_formula_version "$f"; done | palette_sort_unique); do
    echo "Downloading $version"
    if ! palette_download "$version" "$tmp/palette"; then
      fail "$FORMULA_DIR" "$(palette_url "$version") is missing or not a macOS arm64 binary"
      continue
    fi
    got=$(palette_sha256 "$tmp/palette")
    echo "sha256 $got"
    for f in "$FORMULA_DIR"/*.rb; do
      [ "$(palette_formula_version "$f")" = "$version" ] || continue
      grep -q "sha256 \"$got\"" "$f" || fail "$f" "sha256 does not match the $version download ($got)"
    done
  done
fi

if [ "$errors" -gt 0 ]; then
  echo "$errors problem(s) found"
  exit 1
fi
echo "All formulae OK"
