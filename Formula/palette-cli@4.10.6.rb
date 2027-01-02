class PaletteCliAT4106 < Formula
  desc "Spectro Cloud Palette CLI (4.10.6)"
  homepage "https://docs.spectrocloud.com/automation/palette-cli/"
  url "https://software.spectrocloud.com/palette-cli/v4.10.6/darwin-arm64/cli/palette"
  sha256 "044af7d75b0327a3351cd04a04bcb350c057b03e12be5e95f8c754a8f40b9168"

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
