class PaletteCliAT4103 < Formula
  desc "Spectro Cloud Palette CLI (4.10.3)"
  homepage "https://docs.spectrocloud.com/automation/palette-cli/"
  url "https://software.spectrocloud.com/palette-cli/v4.10.3/darwin-arm64/cli/palette"
  sha256 "5f8830c6b6fad45d5977652bdb38b54a908fef3a1f735d72a38f7a4493dbf07c"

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
