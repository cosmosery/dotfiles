#!/usr/bin/env bash
set -euo pipefail

# Fast key repeat & disable accent popup
defaults write -g KeyRepeat -int 2
defaults write -g InitialKeyRepeat -int 15
defaults write -g ApplePressAndHoldEnabled -bool false

# Seal Dock (replaced by SketchyBar workspace/app bar)
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock autohide-delay -float 1000

# Auto-hide native Menu Bar (SketchyBar sits at y=0 inside notch band)
defaults write -g _HIHideMenuBar -bool true
osascript -e 'tell application "System Events" to set autohide menu bar of dock preferences to true' || true

# Trackpad three-finger drag & Ctrl+Cmd drag anywhere on window
defaults write com.apple.AppleMultitouchTrackpad TrackpadThreeFingerDrag -bool true
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad TrackpadThreeFingerDrag -bool true
defaults write com.apple.AppleMultitouchTrackpad Dragging -bool false
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Dragging -bool false
defaults write -g NSWindowShouldDragOnGesture -bool true

killall Dock || true
/System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u 2>/dev/null || true
echo "Applied macOS defaults."
