class PaletteCliAT4923 < Formula
  desc "Spectro Cloud Palette CLI (4.9.23)"
  homepage "https://docs.spectrocloud.com/automation/palette-cli/"
  url "https://software.spectrocloud.com/palette-cli/v4.9.23/darwin-arm64/cli/palette"
  sha256 "8cf3c7c3257d0a7a293f0e5a373fc24e7f32f40214c06138209ad5c0477ab9f4"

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
