class PaletteCliAT4817 < Formula
  desc "Spectro Cloud Palette CLI (4.8.17)"
  homepage "https://docs.spectrocloud.com/automation/palette-cli/"
  url "https://software.spectrocloud.com/palette-cli/v4.8.17/darwin-arm64/cli/palette"
  sha256 "44536efff2e5db8fb1767f280725f70a658be16330bc55e35295172d386f9059"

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
