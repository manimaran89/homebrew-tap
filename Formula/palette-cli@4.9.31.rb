class PaletteCliAT4931 < Formula
  desc "Spectro Cloud Palette CLI (4.9.31)"
  homepage "https://docs.spectrocloud.com/automation/palette-cli/"
  url "https://software.spectrocloud.com/palette-cli/v4.9.31/darwin-arm64/cli/palette"
  sha256 "65d36bd03b24bb3016bda92cb73bb3a3f89edf2f52ee39dbe77b02274416cf0a"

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
