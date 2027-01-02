#!/usr/bin/env bash
# Updates one Palette CLI formula to the newest darwin-arm64 release on its track.
#
# Usage: bump-palette.sh [--detect] [--formula FILE] [VERSION]
#   --formula FILE  formula to update (default Formula/palette-cli.rb). Its track comes
#                   from the file name: palette-cli.rb follows every release,
#                   palette-cli@X.Y.rb follows only X.Y.* releases.
#   VERSION         e.g. 4.11.4. If omitted, the newest published version on the
#                   track is detected. A VERSION off the track, or not newer than
#                   the formula's, is reported as changed=false (never a downgrade).
#   --detect        only report whether a newer version exists; download nothing and
#                   leave the formula untouched (cheap enough to run every few minutes).
#
# Environment:
#   PALETTE_SHA256    skip the download and pin this checksum (apply-bump.sh computes
#                     it once for every formula moving to the same version)
#   PALETTE_BASE_URL  release host (default https://software.spectrocloud.com/palette-cli)
#
# software.spectrocloud.com does not allow listing its folders, so detection
# probes candidate versions newer than the formula's with HEAD requests, and
# repeats from the newest hit. Track "all" probes the next patches, next minors
# and next major; track "X.Y" probes only the next X.Y patches.
#
# Writes changed=true|false and version=X.Y.Z to $GITHUB_OUTPUT when set.
set -euo pipefail

# shellcheck source=SCRIPTDIR/palette-lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/palette-lib.sh"

detect_only=false
FORMULA="${FORMULA:-Formula/$PALETTE_FORMULA.rb}"
while [ $# -gt 0 ]; do
  case "$1" in
    --detect) detect_only=true; shift ;;
    --formula) FORMULA="$2"; shift 2 ;;
    *) break ;;
  esac
done

PATCH_GAP="${PATCH_GAP:-10}"     # patches past the current one to try
MINOR_GAP="${MINOR_GAP:-2}"      # minors past the current one to try (track "all")
PATCH_RANGE="${PATCH_RANGE:-40}" # patches 0..N to try in a new minor/major (track "all");
                                 # a line's first darwin-arm64 build can be late (4.9 began at 4.9.19)

output() {
  [ -n "${GITHUB_OUTPUT:-}" ] && echo "$1" >>"$GITHUB_OUTPUT"
  return 0
}

candidates() {
  local track="$1" major minor patch i j k
  IFS=. read -r major minor patch <<<"$2"
  for ((i = patch + 1; i <= patch + PATCH_GAP; i++)); do echo "$major.$minor.$i"; done
  [ "$track" = all ] || return 0
  for ((j = minor + 1; j <= minor + MINOR_GAP; j++)); do
    for ((k = 0; k <= PATCH_RANGE; k++)); do echo "$major.$j.$k"; done
  done
  for ((j = 0; j <= MINOR_GAP; j++)); do
    for ((k = 0; k <= PATCH_RANGE; k++)); do echo "$((major + 1)).$j.$k"; done
  done
}

# Prints the newest published version among the candidates above $2, if any.
find_newer() {
  # $0/$1 must expand inside the `sh -c` child (as base URL/platform), not here.
  # shellcheck disable=SC2016
  candidates "$1" "$2" |
    xargs -P 16 -I{} sh -c \
      'if [ "$(curl -s -o /dev/null -w "%{http_code}" -I "$0/v{}/$1/cli/palette")" = 200 ]; then echo {}; fi' \
      "$PALETTE_BASE_URL" "$PALETTE_PLATFORM" |
    palette_sort | tail -1
}

no_change() {
  echo "$1"
  output "changed=false"
  output "version=$current"
  exit 0
}

[ -f "$FORMULA" ] || { echo "Formula not found: $FORMULA" >&2; exit 1; }
track=$(palette_formula_track "$FORMULA")
[ -n "$track" ] || { echo "Not a palette-cli or palette-cli@X.Y formula: $FORMULA" >&2; exit 1; }
current=$(palette_formula_version "$FORMULA")
[ -n "$current" ] || { echo "Could not read the current version from $FORMULA" >&2; exit 1; }
echo "$FORMULA: version $current, track $track"

target="${1:-}"
target="${target#v}"
if [ -n "$target" ]; then
  palette_is_semver "$target" || { echo "Invalid version: $target" >&2; exit 1; }
  palette_on_track "$target" "$track" || no_change "$target is not on track $track; unchanged."
  palette_version_gt "$target" "$current" || no_change "$target is not newer than $current; unchanged."
  palette_published "$target" || { echo "Not published: $(palette_url "$target")" >&2; exit 1; }
else
  target="$current"
  while next=$(find_newer "$track" "$target") && [ -n "$next" ]; do
    echo "Found newer: $next"
    target="$next"
  done
  [ "$target" != "$current" ] || no_change "Already up to date ($current)."
fi

if [ "$detect_only" = true ]; then
  echo "Newer version available: $current -> $target"
  output "changed=true"
  output "version=$target"
  exit 0
fi

sha="${PALETTE_SHA256:-}"
if [ -z "$sha" ]; then
  echo "Downloading $target to compute its checksum..."
  tmp=$(mktemp)
  trap 'rm -f "$tmp"' EXIT
  palette_download "$target" "$tmp"
  sha=$(palette_sha256 "$tmp")
fi
echo "sha256: $sha"

V="$target" SHA="$sha" perl -pi -e '
  s{palette-cli/v[0-9]+\.[0-9]+\.[0-9]+/}{palette-cli/v$ENV{V}/};
  s{sha256 "[0-9a-f]{64}"}{sha256 "$ENV{SHA}"};
' "$FORMULA"

echo "Updated $FORMULA: $current -> $target"
output "changed=true"
output "version=$target"
