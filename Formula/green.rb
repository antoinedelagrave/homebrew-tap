class Green < Formula
  desc "Terminal UI for AirDrop: send files, folders and URLs to nearby Apple devices"
  homepage "https://github.com/antoinedelagrave/green"
  url "https://github.com/antoinedelagrave/green/archive/refs/tags/v0.2.0.tar.gz"
  sha256 "3e9ffd186d4f50080f12c70a63bc18a5441d3e59fbb096c1fc4d4051011efae2"
  license "MIT"

  depends_on "rust" => :build
  # Apple frameworks: Sharing (private), CoreBluetooth, CoreFoundation.
  depends_on :macos

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match "green #{version}", shell_output("#{bin}/green --version")
  end
end
