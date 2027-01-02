class PaletteCliAT4926 < Formula
  desc "Spectro Cloud Palette CLI (4.9.26)"
  homepage "https://docs.spectrocloud.com/automation/palette-cli/"
  url "https://software.spectrocloud.com/palette-cli/v4.9.26/darwin-arm64/cli/palette"
  sha256 "cd4022dedd3f49349d912286015a871b9898085aebb0de88cb9547a5c5a68ee1"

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
