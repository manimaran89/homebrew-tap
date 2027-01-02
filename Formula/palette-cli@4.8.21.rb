class PaletteCliAT4821 < Formula
  desc "Spectro Cloud Palette CLI (4.8.21)"
  homepage "https://docs.spectrocloud.com/automation/palette-cli/"
  url "https://software.spectrocloud.com/palette-cli/v4.8.21/darwin-arm64/cli/palette"
  sha256 "d7dde520d52822a7aef6fb161e3081866a3bc41dd2328958b812782bb6036ad2"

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
