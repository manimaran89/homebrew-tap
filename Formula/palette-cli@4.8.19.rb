class PaletteCliAT4819 < Formula
  desc "Spectro Cloud Palette CLI (4.8.19)"
  homepage "https://docs.spectrocloud.com/automation/palette-cli/"
  url "https://software.spectrocloud.com/palette-cli/v4.8.19/darwin-arm64/cli/palette"
  sha256 "478fc6744059ad40e75170ae3ef63f6b9560a7d54f95d866f85c37af1b441214"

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
