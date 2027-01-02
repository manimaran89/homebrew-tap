#!/usr/bin/env bash
# Plans formula bumps across every Palette CLI formula, grouped by release version.
#
# Usage: plan-bumps.sh [--skip-open] [VERSION]
#   VERSION      pin one release (e.g. from a release pipeline); every formula whose
#                track includes it and is older moves to it. Empty = detect per formula.
#   --skip-open  drop versions that already have a bump-palette-<version> branch on
#                origin (their PR is waiting for review).
#
# Prints a JSON array, one entry per release version, e.g.
#   [{"version":"4.10.24","formulae":["Formula/palette-cli.rb","Formula/palette-cli@4.10.rb"],"new_line":""},
#    {"version":"4.11.0","formulae":["Formula/palette-cli.rb"],"new_line":"4.11"}]
# new_line is set when palette-cli.rb moves into a minor that has no palette-cli@X.Y.rb yet.
# Formulae with `disable!` are skipped. Writes plan=<json> and has_work=true|false
# to $GITHUB_OUTPUT when set.
set -euo pipefail

here="$(dirname "${BASH_SOURCE[0]}")"
# shellcheck source=SCRIPTDIR/palette-lib.sh
source "$here/palette-lib.sh"

skip_open=false
if [ "${1:-}" = "--skip-open" ]; then
  skip_open=true
  shift
fi
pin="${1:-}"
pin="${pin#v}"

FORMULA_DIR="${FORMULA_DIR:-Formula}"
pairs=$(mktemp)
trap 'rm -f "$pairs" "$pairs.out"' EXIT

for formula in "$FORMULA_DIR/$PALETTE_FORMULA.rb" "$FORMULA_DIR/$PALETTE_FORMULA"@*.rb; do
  [ -f "$formula" ] || continue
  [ -n "$(palette_formula_track "$formula")" ] || continue
  if grep -q '^ *disable!' "$formula"; then
    echo "Skipping disabled $formula" >&2
    continue
  fi
  : >"$pairs.out"
  GITHUB_OUTPUT="$pairs.out" bash "$here/bump-palette.sh" --detect --formula "$formula" "$pin" >&2
  if grep -qx 'changed=true' "$pairs.out"; then
    printf '%s %s\n' "$(sed -n 's/^version=//p' "$pairs.out")" "$formula" >>"$pairs"
  fi
done

plan="[]"
for version in $(cut -d' ' -f1 "$pairs" | palette_sort_unique); do
  if [ "$skip_open" = true ] &&
    git ls-remote --exit-code --heads origin "bump-palette-$version" >/dev/null 2>&1; then
    echo "bump-palette-$version already exists; its PR is waiting for review." >&2
    continue
  fi
  formulae=$(awk -v v="$version" '$1 == v { print $2 }' "$pairs" | jq -R . | jq -sc .)
  line="${version%.*}"
  new_line=""
  if jq -e --arg f "$FORMULA_DIR/$PALETTE_FORMULA.rb" 'index($f) != null' <<<"$formulae" >/dev/null &&
    [ ! -f "$FORMULA_DIR/$PALETTE_FORMULA@$line.rb" ]; then
    new_line="$line"
  fi
  plan=$(jq -c --arg v "$version" --argjson f "$formulae" --arg n "$new_line" \
    '. + [{version: $v, formulae: $f, new_line: $n}]' <<<"$plan")
done

echo "$plan"
if [ -n "${GITHUB_OUTPUT:-}" ]; then
  echo "plan=$plan" >>"$GITHUB_OUTPUT"
  if [ "$plan" = "[]" ]; then echo "has_work=false"; else echo "has_work=true"; fi >>"$GITHUB_OUTPUT"
fi
