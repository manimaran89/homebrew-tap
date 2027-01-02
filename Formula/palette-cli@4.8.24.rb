class PaletteCliAT4824 < Formula
  desc "Spectro Cloud Palette CLI (4.8.24)"
  homepage "https://docs.spectrocloud.com/automation/palette-cli/"
  url "https://software.spectrocloud.com/palette-cli/v4.8.24/darwin-arm64/cli/palette"
  sha256 "43f05dd8041433f2ecb456f0507ce384e4c7a6c2ae2aed3d3321cd018d0a55eb"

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
