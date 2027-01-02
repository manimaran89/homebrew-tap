class PaletteCliAT4104 < Formula
  desc "Spectro Cloud Palette CLI (4.10.4)"
  homepage "https://docs.spectrocloud.com/automation/palette-cli/"
  url "https://software.spectrocloud.com/palette-cli/v4.10.4/darwin-arm64/cli/palette"
  sha256 "c8b421f2dd6415faa63d4304c75ff54d3ce92bb8781b5f3fc0fa25de803c8bf5"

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
