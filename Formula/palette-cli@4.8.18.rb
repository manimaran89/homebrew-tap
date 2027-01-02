class PaletteCliAT4818 < Formula
  desc "Spectro Cloud Palette CLI (4.8.18)"
  homepage "https://docs.spectrocloud.com/automation/palette-cli/"
  url "https://software.spectrocloud.com/palette-cli/v4.8.18/darwin-arm64/cli/palette"
  sha256 "d66e684a13539b180130e8bbd15c9d8b5b397b82aa38fc1e21bd2e4235e5112a"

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
