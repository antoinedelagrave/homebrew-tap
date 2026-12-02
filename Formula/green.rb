class Green < Formula
  desc "Terminal UI for AirDrop: send files, folders and URLs to nearby Apple devices"
  homepage "https://github.com/antoinedelagrave/green"
  url "https://github.com/antoinedelagrave/green/archive/refs/tags/v0.2.1.tar.gz"
  sha256 "630a86a83189e9dfa8046227ef83f52e957094e3d4853927a9718f6d477b7e19"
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
