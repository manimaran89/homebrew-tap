class PaletteCli < Formula
  desc "Spectro Cloud Palette CLI"
  homepage "https://docs.spectrocloud.com/automation/palette-cli/"

  if OS.mac? && Hardware::CPU.arm?
    url "https://software.spectrocloud.com/palette-cli/v4.9.32/darwin-arm64/cli/palette"
    sha256 "27ff347ba3a0fa4c91748e789cba1bb92de2ffeee56a0d299a3a14222a418458"
  end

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
