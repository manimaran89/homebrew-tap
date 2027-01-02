class PaletteCliAT4100 < Formula
  desc "Spectro Cloud Palette CLI (4.10.0)"
  homepage "https://docs.spectrocloud.com/automation/palette-cli/"
  url "https://software.spectrocloud.com/palette-cli/v4.10.0/darwin-arm64/cli/palette"
  sha256 "9aa4e8e26de623b35c39a357cbfc8f6e6feb50896d3549ae6b05f5a5beb3cc54"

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
