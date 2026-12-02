class Green < Formula
  desc "Terminal UI for AirDrop: send files, folders and URLs to nearby Apple devices"
  homepage "https://github.com/antoinedelagrave/green"
  url "https://github.com/antoinedelagrave/green/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "889ddfd522bad7ac2d001faf75660505853e74cd193ce2dccee9acea3ebf7a5d"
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
