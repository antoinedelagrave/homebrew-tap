class Green < Formula
  desc "Terminal UI for AirDrop: send files, folders and URLs to nearby Apple devices"
  homepage "https://github.com/antoinedelagrave/green"
  url "https://github.com/antoinedelagrave/green/archive/refs/tags/v0.3.0.tar.gz"
  sha256 "a4b366792f5f3fce93d5f04b7ae0a64f13851f53b16d641ff32ad31fa6b8823d"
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
