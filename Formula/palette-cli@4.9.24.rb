class PaletteCliAT4924 < Formula
  desc "Spectro Cloud Palette CLI (4.9.24)"
  homepage "https://docs.spectrocloud.com/automation/palette-cli/"
  url "https://software.spectrocloud.com/palette-cli/v4.9.24/darwin-arm64/cli/palette"
  sha256 "086856d4d234ba00a22c20c13a71a9e4125454fc348062b5f82d23c779c07a68"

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
