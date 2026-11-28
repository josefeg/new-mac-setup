#!/usr/bin/env bash
# Apply macOS user defaults. Safe to re-run.

set -euo pipefail

# Global: disable automatic text substitutions
defaults write NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false

# Finder
defaults write com.apple.finder AppleShowAllExtensions -bool true
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder FXPreferredViewStyle -string Nlsv # or icnv, clmv, Flwv
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true

# Safari is sandboxed: writing its defaults needs Full Disk Access for the terminal.
# Warn instead of failing if that permission is missing.
if ! defaults write com.apple.Safari AutoOpenSafeDownloads -bool false 2>/dev/null; then
  echo "warning: could not set Safari defaults (grant Terminal Full Disk Access and re-run)" >&2
fi

killall Finder 2>/dev/null || true
