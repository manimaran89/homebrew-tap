class PaletteCliAT41015 < Formula
  desc "Spectro Cloud Palette CLI (4.10.15)"
  homepage "https://docs.spectrocloud.com/automation/palette-cli/"
  url "https://software.spectrocloud.com/palette-cli/v4.10.15/darwin-arm64/cli/palette"
  sha256 "fa5a1a938b3dd9042258988aecf314ce2d4405ad919157d028f6c89c14f335df"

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
