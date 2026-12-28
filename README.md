# homebrew-tap
Homebrew tap for installing Palette CLI with the brew command. (OPS-12906)

## Install

```shell
brew tap spectrocloud/tap
brew install palette
```

Or in one step: `brew install spectrocloud/tap/palette`.

Upgrade to the newest pinned release with `brew update && brew upgrade palette`.

Currently published for macOS on Apple Silicon (darwin-arm64), which Palette
CLI ships from v4.10.0 onwards.

## How new releases reach the formula

Releases live at `https://software.spectrocloud.com/palette-cli/v<version>/darwin-arm64/cli/palette`.
That bucket can't be listed and publishes no "latest" pointer or checksum, so
[`scripts/update-palette.sh`](scripts/update-palette.sh) discovers and verifies
releases itself:

1. **Discover.** It starts from the version in `Formula/palette.rb` (never below
   4.10.0) and sends parallel `HEAD` requests to the next patches, the first
   patches of the next minors and the next major (`200` = published,
   `403` = not). It repeats from the highest hit until nothing newer exists.
   Any other HTTP answer aborts the run, so an outage never looks like "no update".
2. **Verify.** It downloads the binary, requires a Mach-O arm64 executable, and on
   Apple Silicon runs it to confirm `Palette CLI version: <version>`.
3. **Checksum.** It computes the sha256 of the downloaded binary.
4. **Pin.** It rewrites `url` and `sha256` in `Formula/palette.rb`.

The [Autobump workflow](.github/workflows/autobump.yml) runs this daily on an
Apple Silicon runner (and on demand, optionally pinned to a version). It then
runs `brew style`, `brew install`, `brew test` and `brew audit --strict --online`,
and opens a PR `autobump/palette-<version>` for review.

Repository settings needed: *Settings → Actions → General → Workflow permissions*:
"Read and write permissions" and "Allow GitHub Actions to create and approve pull requests".
The schedule only runs from the default branch.

## Updating the formula by hand

```shell
scripts/update-palette.sh discover        # newest published darwin-arm64 version
scripts/update-palette.sh check           # exit 0 if newer than the formula
scripts/update-palette.sh apply           # pin the newest version (url + sha256)
scripts/update-palette.sh apply 4.10.22   # pin a specific version
```

Then validate: `brew style Formula/palette.rb` and
`brew audit --strict --online spectrocloud/tap/palette`.

## Bump Palette CLI workflow

The [Bump Palette CLI](.github/workflows/bump-palette.yml) workflow keeps `Formula/palette.rb` on the newest
darwin-arm64 release. Every 6 hours it checks `software.spectrocloud.com/palette-cli/vX.Y.Z/darwin-arm64/`
for a newer version, downloads it, updates the `url` and `sha256`, validates with
`brew style`/`audit`/`install`/`test`, and opens a PR. Merging that PR publishes the new version to
`brew upgrade palette`.

Other ways to trigger it:

- **By hand:** Actions → Bump Palette CLI → Run workflow (optionally enter a version, e.g. `4.11.4`).
- **From the release pipeline** (no waiting for the schedule):
  `gh api repos/<owner>/homebrew-tap/dispatches -f event_type=palette-cli-release -f 'client_payload[version]=4.11.4'`
- **Locally:** `.github/scripts/bump-palette.sh [VERSION]`

Detection probes up to 10 patches past the current version, the next 3 minors and the next major
(patches 0-20), because the bucket does not allow listing. Pass the version explicitly for anything further.

Repository setting needed: Settings → Actions → General → "Allow GitHub Actions to create and approve pull requests".
