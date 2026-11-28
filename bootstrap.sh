#!/usr/bin/env bash
# Set up a new Mac: Homebrew, packages from the Brewfile, macOS settings,
# Dock, oh-my-zsh, GPG key and dotfiles. Safe to re-run.

set -euo pipefail
IFS=$'\n\t'

REPO_URL="https://github.com/josefeg/new-mac-setup.git"
SETUP_BRANCH="${SETUP_BRANCH:-master}" # set to test another branch
DOTFILES_URL="https://github.com/josefeg/dotfiles.git"

TEMP_DIR=$(mktemp -d)
cleanup() {
  # Always log out of Bitwarden and remove the clone, even if a step failed.
  bw logout >/dev/null 2>&1 || true
  rm -rf "$TEMP_DIR"
}
trap cleanup EXIT

# Ask for the password once and keep sudo alive while the script runs:
# the Homebrew installer and some casks need it. Skip the prompt if sudo
# already works without a password.
sudo -n true 2>/dev/null || sudo -v
while true; do sudo -n true; sleep 60; kill -0 "$$" || exit; done 2>/dev/null &

# Homebrew. Its installer also installs the Xcode Command Line Tools (and git).
if [ ! -x /opt/homebrew/bin/brew ]; then
  NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$(/opt/homebrew/bin/brew shellenv)"

git clone --depth 1 --branch "$SETUP_BRANCH" "$REPO_URL" "$TEMP_DIR/new-mac-setup"
SETUP_DIR="$TEMP_DIR/new-mac-setup"

# mas can't sign in to the App Store, so the Brewfile's mas apps need you signed in first.
open -a "App Store"
read -r -p "Sign in to the App Store, then press Enter to continue..."

brew bundle --file "$SETUP_DIR/Brewfile" --no-upgrade

"$SETUP_DIR/macos.sh"
"$SETUP_DIR/dock.sh"

# Install oh-my-zsh before chezmoi: chezmoi puts the zsh plugins under
# ~/.oh-my-zsh/custom, and the installer refuses to run once that folder exists.
# --unattended skips changing the login shell and starting zsh; KEEP_ZSHRC keeps
# any existing .zshrc (chezmoi writes the real one below).
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi

# GPG key from Bitwarden, then dotfiles.
BW_SESSION=$(bw login --raw)
export BW_SESSION

bw sync
bw get notes gpg-key | gpg --import

chezmoi init "$DOTFILES_URL"
chezmoi apply --force
