class PaletteCliAT41019 < Formula
  desc "Spectro Cloud Palette CLI (4.10.19)"
  homepage "https://docs.spectrocloud.com/automation/palette-cli/"
  url "https://software.spectrocloud.com/palette-cli/v4.10.19/darwin-arm64/cli/palette"
  sha256 "8bc157bc436f5ed7f5a02a1a9ff811897436321870a2b6bc912030192457a2c4"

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
