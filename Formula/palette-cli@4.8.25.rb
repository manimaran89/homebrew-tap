class PaletteCliAT4825 < Formula
  desc "Spectro Cloud Palette CLI (4.8.25)"
  homepage "https://docs.spectrocloud.com/automation/palette-cli/"
  url "https://software.spectrocloud.com/palette-cli/v4.8.25/darwin-arm64/cli/palette"
  sha256 "e37660344010fd59a75d0f124e05637553436433ef50a5071d57b0e8b12d336c"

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
