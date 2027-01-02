class PaletteCliAT4101 < Formula
  desc "Spectro Cloud Palette CLI (4.10.1)"
  homepage "https://docs.spectrocloud.com/automation/palette-cli/"
  url "https://software.spectrocloud.com/palette-cli/v4.10.1/darwin-arm64/cli/palette"
  sha256 "6a7b868d6e3e8d59161e85b3ecf1226f0cbbcc781635fde716694ba670af256e"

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
