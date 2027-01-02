class PaletteCliAT4930 < Formula
  desc "Spectro Cloud Palette CLI (4.9.30)"
  homepage "https://docs.spectrocloud.com/automation/palette-cli/"
  url "https://software.spectrocloud.com/palette-cli/v4.9.30/darwin-arm64/cli/palette"
  sha256 "2d473f96de0f51e86ed418349fe337474843b98f757541cb15a1f93f9799bbaa"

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
