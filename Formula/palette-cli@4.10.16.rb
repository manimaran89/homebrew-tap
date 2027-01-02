class PaletteCliAT41016 < Formula
  desc "Spectro Cloud Palette CLI (4.10.16)"
  homepage "https://docs.spectrocloud.com/automation/palette-cli/"
  url "https://software.spectrocloud.com/palette-cli/v4.10.16/darwin-arm64/cli/palette"
  sha256 "ad9a4749ae545964ebdc6bf72f3dc980100360e4fa28ada05ce18d46a51f2279"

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
