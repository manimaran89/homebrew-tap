class PaletteCliAT4928 < Formula
  desc "Spectro Cloud Palette CLI (4.9.28)"
  homepage "https://docs.spectrocloud.com/automation/palette-cli/"
  url "https://software.spectrocloud.com/palette-cli/v4.9.28/darwin-arm64/cli/palette"
  sha256 "c30eb1a0ad55ec7281ce6fc3f6b226a8aeeabd17dd60a065d13a937b2fd938fa"

  keg_only :versioned_formula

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
