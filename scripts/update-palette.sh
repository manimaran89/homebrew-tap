#!/usr/bin/env bash
# Find the newest Palette CLI release for darwin-arm64 and bump
# Formula/palette.rb to it (url + sha256).
#
# Why probing: https://software.spectrocloud.com/palette-cli/ is S3 behind
# CloudFront with listing disabled. An existing object answers 200, a missing
# one 403. There is no "latest" pointer and no published checksum, so versions
# are discovered with HEAD requests and the sha256 is computed from the binary.
#
# darwin-arm64 builds exist from 4.10.0 onwards; nothing older is considered.
#
# Usage:
#   scripts/update-palette.sh discover         print the newest published version
#   scripts/update-palette.sh check            exit 0 if newer than the formula, 1 if not
#   scripts/update-palette.sh apply [VERSION]  verify + pin VERSION (default: newest)
#
# Environment (optional):
#   PALETTE_BASE_URL    default https://software.spectrocloud.com/palette-cli
#   PATCH_WINDOW        patches probed past the current one     (default 10)
#   MINOR_WINDOW        minors probed past the current one      (default 3)
#   NEW_MINOR_PATCHES   patches probed in a new minor/major     (default 10)
#   PROBE_PARALLEL      concurrent HEAD requests                (default 16)
#   SKIP_EXEC_CHECK=1   don't run the binary (non-arm64 hosts)
#   GITHUB_OUTPUT       when set, key=value results are appended for Actions

set -euo pipefail

BASE_URL="${PALETTE_BASE_URL:-https://software.spectrocloud.com/palette-cli}"
PLATFORM="darwin-arm64"
MIN_VERSION="4.10.0"
PATCH_WINDOW="${PATCH_WINDOW:-10}"
MINOR_WINDOW="${MINOR_WINDOW:-3}"
NEW_MINOR_PATCHES="${NEW_MINOR_PATCHES:-10}"
PROBE_PARALLEL="${PROBE_PARALLEL:-16}"

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FORMULA="$ROOT/Formula/palette.rb"

log() { printf '%s\n' "$*" >&2; }
die() { log "error: $*"; exit 2; }
out() { if [ -n "${GITHUB_OUTPUT:-}" ]; then printf '%s=%s\n' "$1" "$2" >>"$GITHUB_OUTPUT"; fi; }

binary_url() { printf '%s/v%s/%s/cli/palette' "$BASE_URL" "$1" "$PLATFORM"; }

vsort() { sort -t. -k1,1n -k2,2n -k3,3n; }
version_ge() { [ "$(printf '%s\n%s\n' "$1" "$2" | vsort | tail -n1)" = "$1" ]; }
version_gt() { [ "$1" != "$2" ] && version_ge "$1" "$2"; }
is_semver() { [[ "$1" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; }

formula_version() {
  [ -f "$FORMULA" ] || return 0
  sed -nE "s#.*palette-cli/v([0-9]+\.[0-9]+\.[0-9]+)/$PLATFORM/.*#\1#p" "$FORMULA" | head -n1
}

# Print VERSION if its darwin-arm64 binary is published. Any answer other than
# 200/403/404 (outage, throttling) aborts the run so a transient failure can
# never be mistaken for "no newer release".
probe_one() {
  local code
  code="$(curl -sS -o /dev/null -I -w '%{http_code}' --retry 3 --retry-all-errors \
          --max-time 20 "$(binary_url "$1")" 2>/dev/null || true)"
  case "$code" in
    200) printf '%s\n' "$1" ;;
    403|404) ;;
    *) log "error: HTTP '$code' probing v$1"; exit 255 ;;
  esac
}
export -f probe_one binary_url log
export BASE_URL PLATFORM

# Versions one step ahead of MAJOR.MINOR.PATCH.
candidates() {
  local maj min pat i m
  IFS=. read -r maj min pat <<<"$1"
  for ((i = pat + 1; i <= pat + PATCH_WINDOW; i++)); do echo "$maj.$min.$i"; done
  for ((m = min + 1; m <= min + MINOR_WINDOW; m++)); do
    for ((i = 0; i < NEW_MINOR_PATCHES; i++)); do echo "$maj.$m.$i"; done
  done
  for ((i = 0; i < NEW_MINOR_PATCHES; i++)); do echo "$((maj + 1)).0.$i"; done
}

# Probe versions read from stdin; print the highest published one.
# Fails if any probe failed. Callers must check the status: bash does not
# apply `set -e` inside $(...), so an ignored failure would read as "nothing newer".
probe_all() {
  local hits
  hits="$(xargs -P "$PROBE_PARALLEL" -I{} bash -c 'probe_one "$1"' _ {})" \
    || die "probing failed; aborting so an outage is not reported as 'up to date'"
  if [ -n "$hits" ]; then printf '%s\n' "$hits" | vsort | tail -n1; fi
}

# Climb from START (inclusive) to the newest published version.
discover() {
  local start="$1" best found
  best="$(echo "$start" | probe_all)" || exit 2
  while :; do
    found="$(candidates "${best:-$start}" | probe_all)" || exit 2
    [ -z "$found" ] && break
    log "found v$found"
    best="$found"
  done
  [ -n "$best" ] || die "no darwin-arm64 release found at or after v$start"
  printf '%s\n' "$best"
}

# Download, sanity-check and hash a release; prints the sha256.
fetch_and_verify() {
  local version="$1" dir sha
  dir="$(mktemp -d)"
  # shellcheck disable=SC2064
  trap "rm -rf '$dir'" RETURN
  log "downloading $(binary_url "$version")"
  curl -fsSL --retry 3 -o "$dir/palette" "$(binary_url "$version")"

  file -b "$dir/palette" | grep -q 'Mach-O 64-bit executable arm64' \
    || die "v$version is not a Mach-O arm64 executable: $(file -b "$dir/palette")"

  if [ "${SKIP_EXEC_CHECK:-0}" != 1 ] && [ "$(uname -sm)" = "Darwin arm64" ]; then
    chmod 0755 "$dir/palette"
    "$dir/palette" version 2>&1 | grep -q "Palette CLI version: $version" \
      || die "v$version binary does not report 'Palette CLI version: $version'"
    log "binary reports Palette CLI version: $version"
  fi

  sha="$(shasum -a 256 "$dir/palette" | awk '{print $1}')"
  log "sha256 $sha"
  printf '%s\n' "$sha"
}

rewrite_formula() {
  local version="$1" sha="$2" tmp
  tmp="$(mktemp)"
  sed -E \
    -e "s#(palette-cli/v)[0-9]+\.[0-9]+\.[0-9]+(/$PLATFORM/)#\1$version\2#" \
    -e "s#(sha256 \")[0-9a-f]{64}(\")#\1$sha\2#" \
    "$FORMULA" >"$tmp"
  grep -q "v$version/$PLATFORM/" "$tmp" && grep -q "\"$sha\"" "$tmp" \
    || { rm -f "$tmp"; die "formula rewrite failed"; }
  cat "$tmp" >"$FORMULA" && rm -f "$tmp"
}

main() {
  local cmd="${1:-discover}" cur start latest sha hit
  [ -f "$FORMULA" ] || die "formula not found at $FORMULA"
  cur="$(formula_version)"
  out current "${cur:-none}"

  # Start from the formula's version, never below the first darwin-arm64 release.
  start="$MIN_VERSION"
  if [ -n "$cur" ] && version_gt "$cur" "$MIN_VERSION"; then start="$cur"; fi

  case "$cmd" in
    discover)
      latest="$(discover "$start")" || exit 2; out latest "$latest"; echo "$latest" ;;
    check)
      latest="$(discover "$start")" || exit 2; out latest "$latest"
      if [ -z "$cur" ] || version_gt "$latest" "$cur"; then
        out update_available true; echo "update available: ${cur:-none} -> $latest"
      else
        out update_available false; echo "up to date: $cur"; exit 1
      fi ;;
    apply)
      latest="${2:-}"
      if [ -z "$latest" ]; then
        latest="$(discover "$start")" || exit 2
      else
        latest="${latest#v}"
        is_semver "$latest" || die "'$latest' is not MAJOR.MINOR.PATCH"
        version_ge "$latest" "$MIN_VERSION" || die "darwin-arm64 builds start at v$MIN_VERSION"
        hit="$(probe_one "$latest")" || die "could not probe v$latest"
        [ -n "$hit" ] || die "v$latest is not published for $PLATFORM"
      fi
      out latest "$latest"
      if [ "$latest" = "$cur" ]; then
        out updated false; echo "already at $cur"; exit 0
      fi
      sha="$(fetch_and_verify "$latest")"
      rewrite_formula "$latest" "$sha"
      out updated true; out sha256 "$sha"
      echo "updated formula: ${cur:-none} -> $latest ($sha)" ;;
    *) die "unknown command '$cmd' (discover|check|apply [VERSION])" ;;
  esac
}

main "$@"
