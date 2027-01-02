class PaletteCliAT41022 < Formula
  desc "Spectro Cloud Palette CLI (4.10.22)"
  homepage "https://docs.spectrocloud.com/automation/palette-cli/"
  url "https://software.spectrocloud.com/palette-cli/v4.10.22/darwin-arm64/cli/palette"
  sha256 "28b60066add52bdda067c5bf5286038cd6891f0ac5ed3e0aec2fdcc995177b30"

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
