class PaletteCliAT4822 < Formula
  desc "Spectro Cloud Palette CLI (4.8.22)"
  homepage "https://docs.spectrocloud.com/automation/palette-cli/"
  url "https://software.spectrocloud.com/palette-cli/v4.8.22/darwin-arm64/cli/palette"
  sha256 "05f6d42a58b1cda78a8a77e90c752f6c213732688e4a9cfa2d6f83b713485536"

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
