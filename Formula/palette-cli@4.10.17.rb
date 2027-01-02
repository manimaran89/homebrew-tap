class PaletteCliAT41017 < Formula
  desc "Spectro Cloud Palette CLI (4.10.17)"
  homepage "https://docs.spectrocloud.com/automation/palette-cli/"
  url "https://software.spectrocloud.com/palette-cli/v4.10.17/darwin-arm64/cli/palette"
  sha256 "dfb23c782466ea80b3bfb0aeba48f78806cbba0efd80cc86c1dd8ab51ff4bf67"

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
