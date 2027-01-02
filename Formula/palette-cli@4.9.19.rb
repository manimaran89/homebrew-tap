class PaletteCliAT4919 < Formula
  desc "Spectro Cloud Palette CLI (4.9.19)"
  homepage "https://docs.spectrocloud.com/automation/palette-cli/"
  url "https://software.spectrocloud.com/palette-cli/v4.9.19/darwin-arm64/cli/palette"
  sha256 "a6e341d74efa7f1a7453a9b1352052f9fb81d9e65b59185cfc87db5d4cab6840"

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
