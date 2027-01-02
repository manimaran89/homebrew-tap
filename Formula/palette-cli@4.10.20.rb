class PaletteCliAT41020 < Formula
  desc "Spectro Cloud Palette CLI (4.10.20)"
  homepage "https://docs.spectrocloud.com/automation/palette-cli/"
  url "https://software.spectrocloud.com/palette-cli/v4.10.20/darwin-arm64/cli/palette"
  sha256 "b16c826baf42089bfde68e27226437012d16d9a4b4a2712c5ea7806ed10b29d1"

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
