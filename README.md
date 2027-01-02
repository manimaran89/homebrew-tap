# homebrew-tap
Homebrew tap for installing Palette CLI with the brew command. (OPS-12906)

## Install

This tap covers Palette CLI for macOS on Apple Silicon (darwin-arm64) from the 4.10 line on. Not
every patch has a darwin-arm64 build (for example 4.10.13 doesn't), so there is no `palette-cli@4.10.13`.

| You want | Command |
|---|---|
| The newest release | `brew install spectrocloud/tap/palette-cli` |
| The newest patch of one release line (e.g. to match a Palette 4.10 environment) | `brew install spectrocloud/tap/palette-cli@4.10` |
| One exact release, e.g. 4.10.16 | `brew install spectrocloud/tap/palette-cli@4.10.16` |

The formulae are named `palette-cli`; the command they install is `palette`.

`brew upgrade` keeps each one on its own track: `palette-cli` moves to every new release,
`palette-cli@4.10` only to newer 4.10.x patches, and an exact version such as
`palette-cli@4.10.16` never changes.

Release-line formulae (`palette-cli@X.Y`) and exact versions are keg-only, so several can be
installed next to `palette-cli` without clashing. Homebrew links a `palette-cli@X.Y` onto PATH by itself
only when no other palette-cli formula is installed; otherwise run it with
`$(brew --prefix palette-cli@4.10)/bin/palette`, or put it on PATH with `brew link --force palette-cli@4.10`.

### Supported release lines

| Formula | Follows | Today |
|---|---|---|
| `palette-cli` | every release | 4.10.23 |
| `palette-cli@4.10` | 4.10.x | 4.10.23 |

A `palette-cli@X.Y` formula is added automatically when `palette-cli` moves into a new minor line
(see below). Lines are retired with `deprecate!` (warning), then `disable!` (install refused),
then deleted, following Spectro Cloud's support policy.

### Exact versions

Every published darwin-arm64 release from 4.10.0 on has its own formula,
`Formula/palette-cli@X.Y.Z.rb`, which pins that release and never moves. The bump workflow
adds one for each new release. List them with `brew search /palette-cli@/`.

## How new releases reach the formulae

Releases live at `https://software.spectrocloud.com/palette-cli/v<version>/darwin-arm64/cli/palette`.
The bucket can't be listed and publishes no "latest" pointer or checksum, so the
[Bump Palette CLI](.github/workflows/bump-palette.yml) workflow finds and pins new
releases itself. Each formula's track comes from its file name: `palette-cli.rb` follows every
release, `palette-cli@X.Y.rb` only X.Y.* releases.

1. **Plan (every 5 minutes, Linux).** [`.github/scripts/plan-bumps.sh`](.github/scripts/plan-bumps.sh)
   runs [`bump-palette.sh --detect`](.github/scripts/bump-palette.sh) for every formula. It sends
   `HEAD` requests for newer versions on that formula's track (`palette-cli`: up to 10 patches past
   the current one, and patches 0–40 of the next 2 minors and the next major; `palette-cli@X.Y`: the
   next 10 X.Y patches) and downloads nothing. Results are grouped by release version, and a
   version that already has a `bump-palette-<version>` branch is skipped, so an open bump PR
   isn't rebuilt every 5 minutes.
2. **Bump (Linux, one job per release version).** [`apply-bump.sh`](.github/scripts/apply-bump.sh)
   downloads the binary once, refuses anything that isn't a Mach-O arm64 executable, computes
   its sha256, and rewrites `url` and `sha256` in every formula moving to that version. When
   `palette-cli.rb` enters a minor that has no `palette-cli@X.Y.rb`, it creates that formula too.
   It also creates `palette-cli@<version>.rb` for the exact release.
   `ruby -c` and `brew style` run on every formula. No macOS runner is used, so the darwin-arm64
   binary isn't installed or run in CI: the PR asks the reviewer to `brew install` and
   `brew test` each changed formula on an Apple Silicon Mac.
3. **PR.** One PR `palette <version>` per release, listing each formula's old → new version.
   Merging it publishes the release to `brew upgrade`.

Examples, starting from `palette-cli` and `palette-cli@4.10` at 4.10.23:

| New darwin-arm64 release | PR `palette <version>` changes |
|---|---|
| 4.10.24 | `palette-cli` and `palette-cli@4.10` → 4.10.24; adds `palette-cli@4.10.24` |
| 4.11.0 | `palette-cli` → 4.11.0; adds release line `palette-cli@4.11` and `palette-cli@4.11.0` |
| 4.11.1 | `palette-cli` and `palette-cli@4.11` → 4.11.1; adds `palette-cli@4.11.1` |
| 4.10.25 hotfix after 4.11 | `palette-cli@4.10` → 4.10.25; adds `palette-cli@4.10.25` (`palette-cli` stays on 4.11) |

Two releases found in the same run give two PRs.

A new release is picked up within about 5 minutes of upload. GitHub can start scheduled runs
a few minutes late under load.

Other ways to trigger it:

- **By hand:** Actions → Bump Palette CLI → Run workflow (optionally enter a version, e.g. `4.11.4`).
- **From the release pipeline** (no waiting for the schedule):
  `gh api repos/<owner>/homebrew-tap/dispatches -f event_type=palette-cli-release -f 'client_payload[version]=4.11.4'`
- **Locally:** `.github/scripts/plan-bumps.sh` to see what would move, `.github/scripts/apply-bump.sh <version> "" Formula/palette-cli.rb Formula/palette-cli@4.10.rb` to update, `.github/scripts/check-formulae.sh --download` to verify.

A version outside the detection windows (e.g. a new minor whose first build is past .40) needs
to be passed explicitly.

Before it runs:

- The workflow must be on the default branch; GitHub runs schedules only from there.
- The bump branch and PR are created with a GitHub App token read from Vault
  (`vault.prism.spectrocloud.com`, JWT role `spadex-sc-ent-homebrew-tap-spectrocloud-public`,
  secret `spadex-sc-ent/token/homebrew-tap-spectrocloud-public`) through GitHub OIDC.
  The App needs Contents and Pull requests write access on this repository. Because
  `GITHUB_TOKEN` is not used for writing, no "Read and write permissions" or "Allow GitHub
  Actions to create and approve pull requests" setting is needed, and the bump PR triggers
  the Test formula workflow. Forks stop after detection: the Vault role trusts only this repository.
- GitHub turns off schedules in public repos after 60 days without repository activity;
  re-enable it from the Actions tab if that happens.

Validate a hand edit with `brew style Formula/*.rb` and `.github/scripts/check-formulae.sh --download`.
