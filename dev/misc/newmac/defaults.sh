#!/usr/bin/env bash
# Description: this script changes macOS settings mostly via 'defaults write' commands and then restarts any process required to enable the changes.
#set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Setup TouchID in terminal
target=/etc/pam.d/sudo_local
template=/etc/pam.d/sudo_local.template
if [ ! -e "$target" ]; then
    echo "Turning on sudo in shell"
    sudo cp "$template" "$target"
    sudo vi "$target"
fi

# Security
sysadminctl -screenLock immediate -password -

# Screenshots
echo "Screenshots"
mkdir -p ~/Pictures/Screenshots/
defaults write com.apple.screencapture type jpg
defaults write com.apple.screencapture location-screenshot ~/Pictures/Screenshots/

# Appearance
echo "Appearance"
defaults write -g AppleInterfaceStyleSwitchesAutomatically -bool true

# Desktop & Dock
echo "Desktop & Dock"
defaults write com.apple.dock minimize-to-application -bool true
defaults write com.apple.dock autohide -bool true
defaults write com.apple.WindowManager EnableStandardClickToShowDesktop -bool false
defaults write -g NSQuitAlwaysKeepsWindows -bool true
defaults write com.apple.dock mru-spaces -bool false
defaults write -g AppleSpacesSwitchOnActivate -bool false
defaults write com.apple.dock wvous-tl-corner -int 2
defaults write com.apple.dock wvous-tl-modifier -int 0
defaults write com.apple.dock wvous-tr-corner -int 3
defaults write com.apple.dock wvous-tr-modifier -int 0

## Locate dockutil
if command -v dockutil >/dev/null 2>&1; then
    DOCKUTIL="dockutil"
elif [[ -x "/opt/homebrew/bin/dockutil" ]]; then
    DOCKUTIL="/opt/homebrew/bin/dockutil"
else
    echo "Error: dockutil not found."
    exit 1
fi

## Reset Dock applications
"$DOCKUTIL" --remove all

## Applications to pin
apps=(
    "/Applications/Safari.app"
    "/System/Applications/Utilities/Terminal.app"
    "/System/Applications/Utilities/Activity Monitor.app"
    "/System/Applications/Apps.app"
    "/System/Applications/System Settings.app"
    "/System/Applications/App Store.app"
)

## Add applications
for app in "${apps[@]}"; do
    "$DOCKUTIL" --add "$app" --no-restart
done

### dateadded|datemodified
"$DOCKUTIL" --no-restart --add "~/Downloads" --view grid --display stack --sort datemodified
"$DOCKUTIL" --no-restart --add "~/Pictures/Screenshots" --view grid --display stack --sort dateadded

# Menu Bar
defaults -currentHost write com.apple.controlcenter WiFi -int 18
defaults -currentHost write com.apple.controlcenter Bluetooth -int 18
defaults -currentHost write com.apple.controlcenter Battery -int 2
# TODO: now playing if annoying
defaults write com.apple.TextInputMenu visible -bool false
defaults write com.apple.TextInputMenuAgent "NSStatusItem VisibleCC Item-0" -bool false

# Spotlight
defaults write com.apple.assistant.support "Search Queries Data Sharing Status" -int 2

# Sound
echo "Sound"
## Sound on startup
if [[ "$(nvram StartupMute 2>/dev/null)" != *"StartupMute	%01"* ]]; then
    sudo nvram StartupMute=%01
fi
defaults write -g com.apple.sound.uiaudio.enabled -int 0
defaults write -g com.apple.sound.beep.feedback -int 0

# Mouse
echo "Mouse"
## Built-in trackpad
defaults write com.apple.AppleMultitouchTrackpad Clicking -bool true
## Bluetooth / Magic Trackpad
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool true
## Tap behavior for the current user, including the login screen
defaults -currentHost write NSGlobalDomain com.apple.mouse.tapBehavior -int 1
defaults write NSGlobalDomain com.apple.mouse.tapBehavior -int 1

# Finder global settings
## Home folder by default
defaults write com.apple.finder NewWindowTarget -string "PfHm"
defaults write com.apple.finder ShowRecentTags -bool false
## Advanced section
defaults write -g AppleShowAllExtensions -bool true
defaults write com.apple.finder FXRemoveOldTrashItems -bool true
defaults write com.apple.finder _FXSortFoldersFirst -bool true
## Search in current folder by default
defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"

# Finder view settings
defaults write com.apple.finder FXPreferredGroupBy -string "Name"

# Finder toolbar
defaults write com.apple.finder "NSToolbar Configuration Browser" "$(cat "$SCRIPT_DIR/config/finder-toolbar.plist")"

# Terminal
echo "Terminal"
P="Pro Custom"
defaults write com.apple.Terminal "Window Settings" -dict-add "$P" "$(cat "$SCRIPT_DIR/config/$P.terminal")"
defaults write com.apple.Terminal "Default Window Settings" -string "$P"
defaults write com.apple.Terminal "Startup Window Settings" -string "$P"
## Ability to drag the terminal
defaults write -g NSWindowShouldDragOnGesture -bool true

# TextEdit
defaults write com.apple.TextEdit RichText -bool false
defaults write com.apple.TextEdit NSShowAppCentricOpenPanelInsteadOfUntitledFile -bool false
defaults write -g NSDocumentSaveNewDocumentsToCloud -bool false

# Restarts
echo "Restarts"
/System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u; sleep 0.5
killall Dock; sleep 0.5
killall SystemUIServer; sleep 0.5
killall WindowManager; sleep 0.5
killall ControlCenter; sleep 0.5
killall Finder; sleep 0.5

# END
echo "Done."
echo
