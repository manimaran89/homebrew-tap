class PaletteCliAT4105 < Formula
  desc "Spectro Cloud Palette CLI (4.10.5)"
  homepage "https://docs.spectrocloud.com/automation/palette-cli/"
  url "https://software.spectrocloud.com/palette-cli/v4.10.5/darwin-arm64/cli/palette"
  sha256 "6c16d11ec402e63926e7fefd6f849ef44b0825293e788d89af650da8a42e5ef4"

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
