class Green < Formula
  desc "Terminal UI for AirDrop: send files, folders and URLs to nearby Apple devices"
  homepage "https://github.com/antoinedelagrave/green"
  url "https://github.com/antoinedelagrave/green/archive/refs/tags/v0.3.2.tar.gz"
  sha256 "62a242342a4b3d2df171fdd395836c85cf99e76b3d3c88a60f555eee834ed15c"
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
