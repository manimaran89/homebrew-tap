class PaletteCliAT4823 < Formula
  desc "Spectro Cloud Palette CLI (4.8.23)"
  homepage "https://docs.spectrocloud.com/automation/palette-cli/"
  url "https://software.spectrocloud.com/palette-cli/v4.8.23/darwin-arm64/cli/palette"
  sha256 "346683e2e34e1d8f5414fcdb85883429d1cbdd366c0efd07b51d54a4dc1743eb"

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
