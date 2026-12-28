# homebrew-tap
Homebrew tap for installing Palette CLI with the brew command. (OPS-12906)

## Install

```shell
brew tap spectrocloud/tap
brew install palette
```

Or in one step: `brew install spectrocloud/tap/palette`.

Currently published for macOS on Apple Silicon (darwin-arm64).

## Updating the formula

1. Bump the version in the `url` in `Formula/palette.rb`.
2. Replace `sha256` with the new binary's checksum:
   `curl -sSfL <url> | shasum -a 256`
3. Validate: `brew style Formula/palette.rb` and `brew audit --strict --online spectrocloud/tap/palette`.
