#!/usr/bin/env bash
# Moves a set of formulae to one Palette CLI release: downloads and verifies the
# darwin-arm64 binary once, pins its url + sha256 in every formula given, and
# creates Formula/palette-cli@VERSION.rb for that exact version if it is missing.
#
# Usage: apply-bump.sh VERSION NEW_LINE FORMULA...
#   NEW_LINE  "X.Y" to also create Formula/palette-cli@X.Y.rb for a new release line
#             (from palette_render_formula), or "" for none.
#
# Writes a Markdown list of the changes to $SUMMARY_FILE when set.
set -euo pipefail

here="$(dirname "${BASH_SOURCE[0]}")"
# shellcheck source=SCRIPTDIR/palette-lib.sh
source "$here/palette-lib.sh"

version="$1"
new_line="$2"
shift 2
palette_is_semver "$version" || { echo "Invalid version: $version" >&2; exit 1; }

FORMULA_DIR="${FORMULA_DIR:-Formula}"
summary="${SUMMARY_FILE:-/dev/null}"

tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
echo "Downloading $version to compute its checksum..."
palette_download "$version" "$tmp"
sha=$(palette_sha256 "$tmp")
echo "sha256: $sha"

for formula in "$@"; do
  old=$(palette_formula_version "$formula")
  PALETTE_SHA256="$sha" GITHUB_OUTPUT="" bash "$here/bump-palette.sh" --formula "$formula" "$version"
  echo "- \`$formula\`: $old → $version" >>"$summary"
done

if [ -n "$new_line" ]; then
  [[ "$new_line" =~ ^[0-9]+\.[0-9]+$ ]] || { echo "Invalid release line: $new_line" >&2; exit 1; }
  [[ "$version" == "$new_line".* ]] || { echo "$version is not on line $new_line" >&2; exit 1; }
  file="$FORMULA_DIR/$PALETTE_FORMULA@$new_line.rb"
  [ ! -e "$file" ] || { echo "$file already exists" >&2; exit 1; }
  palette_render_formula "$PALETTE_FORMULA@$new_line" "$version" "$sha" "$new_line release line" >"$file"
  echo "Created $file at $version"
  echo "- \`$file\`: **new release line** at $version" >>"$summary"
fi

# Every release also gets its own never-moving formula, palette-cli@X.Y.Z.
file="$FORMULA_DIR/$PALETTE_FORMULA@$version.rb"
if [ ! -e "$file" ]; then
  palette_render_formula "$PALETTE_FORMULA@$version" "$version" "$sha" "$version" >"$file"
  echo "Created $file"
  echo "- \`$file\`: **new exact version** $version" >>"$summary"
fi
