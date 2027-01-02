class PaletteCliAT4108 < Formula
  desc "Spectro Cloud Palette CLI (4.10.8)"
  homepage "https://docs.spectrocloud.com/automation/palette-cli/"
  url "https://software.spectrocloud.com/palette-cli/v4.10.8/darwin-arm64/cli/palette"
  sha256 "ec65ad0317863710946d447076c2209b96e6c1fd7fe7abae4be54459ddb4476d"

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
