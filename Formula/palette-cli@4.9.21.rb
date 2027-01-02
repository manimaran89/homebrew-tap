class PaletteCliAT4921 < Formula
  desc "Spectro Cloud Palette CLI (4.9.21)"
  homepage "https://docs.spectrocloud.com/automation/palette-cli/"
  url "https://software.spectrocloud.com/palette-cli/v4.9.21/darwin-arm64/cli/palette"
  sha256 "5dc0298704e109cd3a64150fb892fd9a824b8d395e7aab7acc50e68a9fe255d2"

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
