class PaletteCliAT41021 < Formula
  desc "Spectro Cloud Palette CLI (4.10.21)"
  homepage "https://docs.spectrocloud.com/automation/palette-cli/"
  url "https://software.spectrocloud.com/palette-cli/v4.10.21/darwin-arm64/cli/palette"
  sha256 "3665784d1df9fa7726f2fbbdc1a8d6c2354e80981351f3d34860739a68720667"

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
