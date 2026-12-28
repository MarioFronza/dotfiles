#!/usr/bin/env bash
# Applies macOS settings. Idempotent. Some changes need logout to take effect.
set -euo pipefail

# Dock
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock autohide-delay -float 1000
defaults write com.apple.dock launchanim -bool false
defaults write com.apple.dock mineffect -string scale
defaults write com.apple.dock show-recents -bool false
defaults write com.apple.dock tilesize -int 41
defaults write com.apple.dock wvous-br-corner -int 14

# Keyboard and input
defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false
defaults write NSGlobalDomain InitialKeyRepeat -int 15
defaults write NSGlobalDomain KeyRepeat -int 2
defaults write NSGlobalDomain com.apple.swipescrolldirection -bool false

# Appearance and windows
defaults write NSGlobalDomain AppleInterfaceStyle -string Dark
defaults write NSGlobalDomain AppleMiniaturizeOnDoubleClick -bool false

# Finder
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
defaults write com.apple.finder FXPreferredViewStyle -string clmv

# Reduce motion. Writing this domain needs Full Disk Access for the terminal.
defaults write com.apple.universalaccess reduceMotion -bool true

killall Dock Finder SystemUIServer
