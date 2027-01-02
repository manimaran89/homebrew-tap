class PaletteCliAT41018 < Formula
  desc "Spectro Cloud Palette CLI (4.10.18)"
  homepage "https://docs.spectrocloud.com/automation/palette-cli/"
  url "https://software.spectrocloud.com/palette-cli/v4.10.18/darwin-arm64/cli/palette"
  sha256 "cc32720b080326e974ca508973a73b85d5b01512ccb334ac0fb33804f205b43f"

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
