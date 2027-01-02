class PaletteCliAT4109 < Formula
  desc "Spectro Cloud Palette CLI (4.10.9)"
  homepage "https://docs.spectrocloud.com/automation/palette-cli/"
  url "https://software.spectrocloud.com/palette-cli/v4.10.9/darwin-arm64/cli/palette"
  sha256 "e7c9e97d15cdf5dd7a6607077162b1d34ce16a8d3a7e88e0d65099576252c870"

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
