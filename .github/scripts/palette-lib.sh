#!/usr/bin/env bash
# Shared helpers for the Palette CLI tap: release URLs, publication checks,
# verified downloads and formula rendering. Sourced by the bump scripts and by
# the `brew palette-install` command (cmd/brew-palette-install).

PALETTE_BASE_URL="${PALETTE_BASE_URL:-https://software.spectrocloud.com/palette-cli}"
PALETTE_PLATFORM="darwin-arm64"
# Formula name: Formula/palette-cli.rb follows every release, palette-cli@X.Y.rb one line.
PALETTE_FORMULA="palette-cli"
# Used by the scripts that source this file.
# shellcheck disable=SC2034
PALETTE_MIN_VERSION="4.8.17" # first release with a darwin-arm64 build

palette_url() { echo "$PALETTE_BASE_URL/v$1/$PALETTE_PLATFORM/cli/palette"; }

palette_is_semver() { [[ "$1" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; }

palette_sort() { sort -t. -k1,1n -k2,2n -k3,3n; }

palette_sort_unique() { sort -u -t. -k1,1n -k2,2n -k3,3n; }

# palette_version_gt A B: true if A is newer than B.
palette_version_gt() {
  [ "$1" != "$2" ] && [ "$(printf '%s\n%s\n' "$1" "$2" | palette_sort | tail -1)" = "$1" ]
}

# True if the darwin-arm64 binary of VERSION is published.
palette_published() {
  [ "$(curl -s -o /dev/null -w '%{http_code}' -I "$(palette_url "$1")")" = 200 ]
}

# palette_download VERSION FILE: download VERSION to FILE and require a macOS
# arm64 executable. file(1) words it "Mach-O 64-bit executable arm64" on macOS
# and "Mach-O 64-bit arm64 executable" on Linux.
palette_download() {
  local kind
  curl -sSfL --retry 3 -o "$2" "$(palette_url "$1")"
  kind=$(file -b "$2")
  if ! grep -qE 'Mach-O 64-bit.*arm64' <<<"$kind"; then
    echo "Downloaded file is not a macOS arm64 binary: $kind" >&2
    return 1
  fi
  echo "Binary: $kind" >&2
}

palette_sha256() {
  if command -v sha256sum >/dev/null; then
    sha256sum "$1" | cut -d' ' -f1
  else
    shasum -a 256 "$1" | cut -d' ' -f1
  fi
}

# Homebrew's class name for a formula name: palette-cli@4.10 -> PaletteCliAT410.
palette_class_name() {
  local name="$1" base suffix="" part class=""
  base="${name%%@*}"
  [[ "$name" == *@* ]] && suffix="AT${name#*@}"
  local IFS=-
  for part in $base; do
    class+="$(tr '[:lower:]' '[:upper:]' <<<"${part:0:1}")${part:1}"
  done
  printf '%s%s\n' "$class" "${suffix//./}"
}

# palette_render_formula NAME VERSION SHA256 DESC_SUFFIX [KEG_ONLY_REASON]
# Prints a keg-only versioned formula, e.g. palette-cli@4.10 (release line) or
# palette-cli@4.10.16 (exact version, used by `brew palette-install`).
# KEG_ONLY_REASON defaults to :versioned_formula (release lines). Exact versions
# pass a quoted string instead: for :versioned_formula, `brew install` loads every
# sibling formula (palette-cli, palette-cli@*) from every installed tap, and fails when
# one of those taps isn't trusted.
palette_render_formula() {
  local name="$1" version="$2" sha="$3" what="$4" keg_reason="${5:-:versioned_formula}"
  cat <<EOF
class $(palette_class_name "$name") < Formula
  desc "Spectro Cloud Palette CLI ($what)"
  homepage "https://docs.spectrocloud.com/automation/palette-cli/"
  url "$(palette_url "$version")"
  sha256 "$sha"

  keg_only $keg_reason

  depends_on arch: :arm64
  depends_on :macos

  def install
    chmod 0755, "palette"
    bin.install "palette"
    generate_completions_from_executable(bin/"palette", "completion")
  end

  test do
    assert_match "Palette CLI version: #{version}", shell_output("#{bin}/palette version")
  end
end
EOF
}

# Version pinned by a formula file.
palette_formula_version() {
  sed -nE 's#.*palette-cli/v([0-9]+\.[0-9]+\.[0-9]+)/.*#\1#p' "$1" | head -1
}

# Release track of a formula file: "all" for palette-cli.rb, "X.Y" for palette-cli@X.Y.rb.
palette_formula_track() {
  local base
  base=$(basename "$1" .rb)
  case "$base" in
    "$PALETTE_FORMULA") echo all ;;
    "$PALETTE_FORMULA"@*) [[ "${base#"$PALETTE_FORMULA"@}" =~ ^[0-9]+\.[0-9]+$ ]] && echo "${base#"$PALETTE_FORMULA"@}" ;;
  esac
}

# palette_on_track VERSION TRACK
palette_on_track() { [ "$2" = all ] || [[ "$1" == "$2".* ]]; }
