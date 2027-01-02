class PaletteCliAT41014 < Formula
  desc "Spectro Cloud Palette CLI (4.10.14)"
  homepage "https://docs.spectrocloud.com/automation/palette-cli/"
  url "https://software.spectrocloud.com/palette-cli/v4.10.14/darwin-arm64/cli/palette"
  sha256 "5d5143458e0bff283745ac51ffc5ccea7d42368be385b184d56e0c8163f588ae"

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
