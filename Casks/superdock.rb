# Homebrew cask for SuperDock. scripts/release.sh fills in version and sha256; copy this file into the
# apurvamukherjee/homebrew-tap repo (Casks/superdock.rb) after each release. See docs/releasing.md.
cask "superdock" do
  version "1.2.0"
  sha256 "51200d65a6f6db72ce2c15f1f2eb7295f6dff8969566e3c0e01c1acc4a7c1930"

  url "https://github.com/apurvamukherjee/SuperDoc/releases/download/v#{version}/SuperDock-#{version}.dmg"
  name "SuperDock"
  desc "Companion bar and desktop widgets with AI usage limits and a coding-agents board"
  homepage "https://github.com/apurvamukherjee/SuperDoc"

  # No auto_updates: unsigned builds carry no Sparkle key, so only `brew upgrade` can update them.
  depends_on macos: :sonoma

  app "SuperDock.app"

  # Ad-hoc builds aren't notarized, so Gatekeeper refuses a quarantined copy.
  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/SuperDock.app"]
  end

  # After a crash in Dock replacement mode the Dock stays hidden, and zap would trash the restore file. Dropping the
  # never-show delay brings the Dock back on hover.
  # ponytail: leaves autohide on; restoring the saved value needs JSON parsing, which install steps can't do.
  uninstall_postflight_steps do
    if_path_exists "~/Library/Application Support/SuperDock/dock-replaced.json" do
      run "/usr/bin/defaults", args: ["delete", "com.apple.dock", "autohide-delay"], must_succeed: false
      run "/usr/bin/killall", args: ["Dock"], must_succeed: false
    end
  end

  # Quitting first lets SuperDock put the system Dock back if Dock replacement mode was on.
  uninstall quit: "dev.superdock.SuperDock"

  zap trash: [
    "~/Library/Application Support/SuperDock",
    "~/Library/Preferences/dev.superdock.SuperDock.plist",
  ]
end
