class PaletteCliAT4102 < Formula
  desc "Spectro Cloud Palette CLI (4.10.2)"
  homepage "https://docs.spectrocloud.com/automation/palette-cli/"
  url "https://software.spectrocloud.com/palette-cli/v4.10.2/darwin-arm64/cli/palette"
  sha256 "252bf6b5d7b42cf483710d3c9071e0dc15a980b6828fecde3c5c2caf887f5e03"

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
