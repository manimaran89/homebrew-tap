class PaletteCliAT4107 < Formula
  desc "Spectro Cloud Palette CLI (4.10.7)"
  homepage "https://docs.spectrocloud.com/automation/palette-cli/"
  url "https://software.spectrocloud.com/palette-cli/v4.10.7/darwin-arm64/cli/palette"
  sha256 "45596fffb322b233cd9d95849d119e8799aa1bc546012b51879bf17beae7bd84"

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
