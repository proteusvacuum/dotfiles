#!/bin/sh
#
# Sets macOS defaults. Run after the Brewfile is installed so the Dock apps
# exist, then log out and back in for everything to take effect.

set -e

osascript -e 'tell application "System Settings" to quit'

# Appearance
defaults write -g AppleInterfaceStyle -string Dark
defaults write -g AppleIconAppearanceTheme -string RegularDark
defaults write -g AppleReduceDesktopTinting -bool true
defaults write -g AppleShowScrollBars -string WhenScrolling
defaults write -g NSGlassTintAmount -float 1
defaults write -g SLSMenuBarUseBlurredAppearance -bool true
defaults write -g AppleICUForce24HourTime -bool true
defaults write -g AppleMiniaturizeOnDoubleClick -bool false

# Keyboard
defaults write -g KeyRepeat -int 2
defaults write -g InitialKeyRepeat -int 15
defaults write -g AppleKeyboardUIMode -int 2
defaults write -g NSAutomaticCapitalizationEnabled -bool false
defaults write -g NSAutomaticDashSubstitutionEnabled -bool false
defaults write -g NSAutomaticInlinePredictionEnabled -bool false
defaults write -g NSAutomaticPeriodSubstitutionEnabled -bool false
defaults write -g NSAutomaticQuoteSubstitutionEnabled -bool false
defaults write -g NSAutomaticSpellingCorrectionEnabled -bool false
defaults write -g WebAutomaticSpellingCorrectionEnabled -bool false

# Free the shortcuts Emacs needs: ctrl-up/down (Mission Control, application
# windows) and ctrl-space/ctrl-opt-space (input source switching).
disable_hotkey () {
  defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add "$1" \
    "<dict><key>enabled</key><false/><key>value</key><dict><key>type</key><string>standard</string><key>parameters</key><array><integer>$2</integer><integer>$3</integer><integer>$4</integer></array></dict></dict>"
}
disable_hotkey 32 65535 126 8650752
disable_hotkey 33 65535 125 8650752
disable_hotkey 60 32 49 262144
disable_hotkey 61 32 49 786432

# Sound
defaults write -g com.apple.sound.beep.volume -float 0
defaults write -g com.apple.sound.uiaudio.enabled -int 0

# Trackpad: tap to click, tap-and-drag with drag lock
for domain in com.apple.AppleMultitouchTrackpad com.apple.driver.AppleBluetoothMultitouch.trackpad
do
  defaults write "$domain" Clicking -bool true
  defaults write "$domain" Dragging -bool true
  defaults write "$domain" DragLock -bool true
done
defaults -currentHost write -g com.apple.mouse.tapBehavior -int 3

# Dock
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock launchanim -bool false
defaults write com.apple.dock mineffect -string scale
defaults write com.apple.dock show-recents -bool false
defaults write com.apple.dock tilesize -int 45
defaults write com.apple.dock magnification -bool false

# Hot corners: top-left is Mission Control (2), the rest are off (1).
defaults write com.apple.dock wvous-tl-corner -int 2
defaults write com.apple.dock wvous-tl-modifier -int 0
defaults write com.apple.dock wvous-tr-corner -int 1
defaults write com.apple.dock wvous-tr-modifier -int 0
defaults write com.apple.dock wvous-br-corner -int 1
defaults write com.apple.dock wvous-br-modifier -int 0

dock_app () {
  if [ -e "$1" ]
  then
    defaults write com.apple.dock persistent-apps -array-add \
      "<dict><key>tile-data</key><dict><key>file-data</key><dict><key>_CFURLString</key><string>$1</string><key>_CFURLStringType</key><integer>0</integer></dict></dict></dict>"
  fi
}
defaults write com.apple.dock persistent-apps -array
dock_app "/Applications/Claude.app"
dock_app "/Applications/zoom.us.app"
dock_app "/Applications/Emacs.app"
dock_app "/Applications/Ghostty.app"
dock_app "/Applications/Slack.app"
dock_app "/Applications/Firefox Developer Edition.app"
dock_app "/Applications/ChatGPT.app"
dock_app "/Applications/Spotify.app"
dock_app "/Applications/Obsidian.app"
dock_app "/Applications/Firefox.app"
dock_app "/Applications/Bitwarden.app"
dock_app "/System/Applications/System Settings.app"

# Finder
defaults write com.apple.finder FXPreferredViewStyle -string Nlsv
defaults write com.apple.finder FXArrangeGroupViewBy -string Name

# Built-in window tiling off
defaults write com.apple.WindowManager EnableTilingByEdgeDrag -bool false
defaults write com.apple.WindowManager EnableTopTilingByEdgeDrag -bool false
defaults write com.apple.WindowManager EnableTilingOptionAccelerator -bool false
defaults write com.apple.WindowManager EnableTiledWindowMargins -bool false

# Screenshots go to the clipboard
defaults write com.apple.screencapture target -string clipboard
defaults write com.apple.screencapture showsClicks -bool true

/System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u
killall Dock Finder SystemUIServer
