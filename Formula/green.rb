class Green < Formula
  desc "Terminal UI for AirDrop: send files, folders and URLs to nearby Apple devices"
  homepage "https://github.com/antoinedelagrave/green"
  url "https://github.com/antoinedelagrave/green/archive/refs/tags/v0.3.2.tar.gz"
  sha256 "62a242342a4b3d2df171fdd395836c85cf99e76b3d3c88a60f555eee834ed15c"
  license "MIT"

  # Apple frameworks: Sharing (private), CoreBluetooth, CoreFoundation.
  # Elsewhere a placeholder installs instead of failing (see caveats).
  on_macos do
    depends_on "rust" => :build
  end

  def install
    # A Linux release must drop this branch: bump.sh alone keeps the placeholder.
    if OS.mac?
      system "cargo", "install", *std_cargo_args
    else
      # brew refuses an empty install, hence a placeholder with a short note.
      (bin/"green").write <<~SH
        #!/bin/sh
        echo "green runs on macOS only for now. A Linux binary might come soon:" >&2
        echo "#{homepage}" >&2
        exit 1
      SH
    end
  end

  def caveats
    return unless OS.linux?

    <<~EOS
      green runs on macOS only for now: it drives AirDrop through Apple frameworks.
      A Linux binary might come soon. Until then `green` only prints a short note;
      `brew upgrade green` will replace it once a release supports Linux.
    EOS
  end

  test do
    if OS.mac?
      assert_match "green #{version}", shell_output("#{bin}/green --version")
    else
      assert_match "macOS only", shell_output("#{bin}/green 2>&1", 1)
    end
  end
end
