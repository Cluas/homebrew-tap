cask "castor" do
  version "0.1.4"
  sha256 "0e07eda632a2367babfb7496f7711045f76e5d4ecfd1ff0400521fe8229dbc23"

  url "https://github.com/Cluas/castor/releases/download/v#{version}/Castor-#{version}-arm64.dmg"
  name "Castor"
  desc "Native macOS Console, Background Runner & MCP Bridge for Gemini.app Task mode"
  homepage "https://github.com/Cluas/castor"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: ">= :sequoia"

  app "Castor.app"
  binary "#{appdir}/Castor.app/Contents/MacOS/castor", target: "castor"

  postflight do
    system_command "/bin/sh",
                   args: ["-c", 'codesign -dvv "$1" 2>&1 | grep -q "Signature=adhoc" && /usr/bin/tccutil reset Accessibility dev.castor.app || true', "_", "#{appdir}/Castor.app"],
                   must_succeed: false
    system_command "/bin/sh",
                   args: ["-c", 'UID_NUM="$(id -u)"; launchctl print "gui/${UID_NUM}/dev.castor.daemon" >/dev/null 2>&1 && launchctl kickstart -k "gui/${UID_NUM}/dev.castor.daemon" || true'],
                   must_succeed: false
    system_command "/usr/bin/open", args: ["#{appdir}/Castor.app"]
  end

  uninstall launchctl: "dev.castor.daemon",
            quit:      "dev.castor.app"

  zap trash: [
    "~/Library/Application Support/castor",
    "~/Library/LaunchAgents/dev.castor.daemon.plist",
  ]
end
