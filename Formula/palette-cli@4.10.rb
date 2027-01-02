class PaletteCliAT410 < Formula
  desc "Spectro Cloud Palette CLI (4.10 release line)"
  homepage "https://docs.spectrocloud.com/automation/palette-cli/"
  url "https://software.spectrocloud.com/palette-cli/v4.10.23/darwin-arm64/cli/palette"
  sha256 "c070270efbd42fa2ce1b77d89b89e14f090aeb2bbab26179429f06f9fa89b31b"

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
