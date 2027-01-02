class PaletteCliAT4820 < Formula
  desc "Spectro Cloud Palette CLI (4.8.20)"
  homepage "https://docs.spectrocloud.com/automation/palette-cli/"
  url "https://software.spectrocloud.com/palette-cli/v4.8.20/darwin-arm64/cli/palette"
  sha256 "ce9353702ccbfe680c0b67f3a98e5af5d0d3e2964c88799ee6afc7a4c9ac28cb"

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
