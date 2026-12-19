#!/usr/bin/env bash
# Description: this script changes macOS settings mostly via 'defaults write' commands and then restarts any process required to enable the changes.
# This set is ran after manual settings (desktops creation)
#set -euo pipefail

#SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Keyboard
## Desktop switch shortcuts
codes=(18 19 20 21 23 22 26 28)
for i in {0..7}; do
  defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add $((118 + i)) "
    <dict>
      <key>enabled</key><true/>
      <key>value</key><dict>
        <key>type</key><string>standard</string>
        <key>parameters</key><array>
          <integer>65535</integer>
          <integer>${codes[$i]}</integer>
          <integer>262144</integer>
        </array>
      </dict>
    </dict>"
done

# Restarts
echo "Restarts"
# killall SystemUIServer
# killall Dock
# killall WindowManager
# killall Finder
# killall ControlCenter
/System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u

# END
echo "Done."
echo
