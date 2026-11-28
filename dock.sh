#!/usr/bin/env bash
# Set the Dock's apps in one pass. Safe to re-run.
#
# Rewrites the whole app list and restarts the Dock once, instead of moving
# items one by one as dockutil does (which races the Dock process).
# The order of APPS is the order in the Dock. Apps that aren't installed are skipped.
#
# Usage: ./dock.sh [--dry-run]   (--dry-run prints the resolved apps and changes nothing)

set -euo pipefail

APPS=(
  "App Store"
  "Apps"
  "System Settings"
  "Safari"
  "Brave Browser"
  "Messages"
  "Calendar"
  "Visual Studio Code"
  "Notes"
  "WezTerm"
)

SEARCH_DIRS=(
  "/Applications"
  "/System/Applications"
  "/System/Applications/Utilities"
  "/System/Volumes/Preboot/Cryptexes/App/System/Applications" # Safari
)

dry_run=false
[ "${1:-}" = "--dry-run" ] && dry_run=true

find_app() {
  local dir
  for dir in "${SEARCH_DIRS[@]}"; do
    if [ -d "$dir/$1.app" ]; then
      # Resolve symlinks (e.g. /Applications/Safari.app): the Dock drops entries that point at one.
      realpath "$dir/$1.app"
      return 0
    fi
  done
  return 1
}

tiles=()
for app in "${APPS[@]}"; do
  if ! path=$(find_app "$app"); then
    echo "warning: $app not found, skipping" >&2
    continue
  fi
  $dry_run && echo "$path"
  url="file://${path// /%20}/"
  tiles+=("<dict><key>tile-data</key><dict><key>file-data</key><dict><key>_CFURLString</key><string>$url</string><key>_CFURLStringType</key><integer>15</integer></dict></dict></dict>")
done

$dry_run && exit 0

if [ ${#tiles[@]} -eq 0 ]; then
  echo "error: none of the apps were found, leaving the Dock alone" >&2
  exit 1
fi

defaults write com.apple.dock persistent-apps -array "${tiles[@]}"
killall Dock
