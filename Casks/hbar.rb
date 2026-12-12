cask "hbar" do
  version "0.2.0"
  sha256 "44f89dd02d840132e2a3efd05e0abd7b1760970245b5ca4364717d3ffb94afed"

  url "https://github.com/antoinedelagrave/hbar/archive/refs/tags/v#{version}.tar.gz"
  name "Hbar"
  desc "Menu bar LaTeX equations to drag into slides, re-editable, LaTeXiT-compatible"
  homepage "https://github.com/antoinedelagrave/hbar"

  depends_on macos: :sonoma

  app "hbar-#{version}/.build/Hbar.app"
  binary "#{appdir}/Hbar.app/Contents/Helpers/hbar"

  # Built here from the tagged source (needs Swift: Xcode 27 or its command line tools).
  # Brew quarantines the download when it unpacks it, before this runs, and a build makes
  # new files: the app carries no quarantine and opens without a Developer ID signature.
  # SwiftPM's own sandbox cannot nest inside the one these steps run in.
  preflight_steps do
    run "hbar-#{version}/make-app.sh", base: :staged_path, args: ["--disable-sandbox"],
        writable_paths: ["hbar-#{version}"], writable_base: :staged_path
  end

  # The app has moved to Applications and carries the hbar command: the 110 MB build tree
  # would only sit in the Caskroom.
  postflight_steps do
    remove "hbar-#{version}/.build", recursive: true
  end

  zap trash: "~/Library/Preferences/io.github.antoinedelagrave.hbar.plist"

  caveats <<~EOS
    Hbar compiles with your TeX distribution, which a cask cannot install for you:
      brew install --cask mactex-no-gui
  EOS
end
