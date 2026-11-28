# macOS setup

This repository contains the scripts I use to set up a new Mac from scratch, using Homebrew and a few shell scripts. This is an opinionated setup, and is based on what I use. Therefore, PRs for this repo will not be accepted unless they fix a bug in the scripts. If you are interested in customizing the installation, please make a fork of this repository.

## What it does

`bootstrap.sh` runs these steps in order:

1. Installs Homebrew, which also installs the Xcode Command Line Tools.
2. Installs everything in the `Brewfile`: command-line tools, apps, fonts, Mac App Store apps and VS Code extensions.
3. Applies macOS settings with `macos.sh` (Finder, text substitutions, Safari).
4. Sets the apps in the Dock with `dock.sh`.
5. Installs [oh-my-zsh](https://ohmyz.sh).
6. Imports my GPG key from Bitwarden, then applies my [dotfiles](https://github.com/josefeg/dotfiles) with chezmoi. The dotfiles also bring in the zsh plugins and VS Code settings.

Every step is safe to re-run.

## How to use

Before you run the script, give the Terminal app Full Disk Access, which `macos.sh` needs for the Safari settings. Open System Settings and go to Privacy & Security. Find the Full Disk Access permission in the list and click on it. Find Terminal in the list of apps, and enable the permission via the switch on the right. If Terminal is not in the list, you can add it via the plus sign at the bottom.

Then open the Terminal app and run the script. You do not need to clone the repository first:

```shell
bash -c "$(curl -sSL https://raw.githubusercontent.com/josefeg/new-mac-setup/master/bootstrap.sh)"
```

The script stops to ask for a few things:

- Your password, once at the start, for Homebrew and apps that need admin rights.
- To sign in to the App Store. The Mac App Store apps can't install until you do, and `mas` can't sign in for you.
- Your Bitwarden login, to fetch the GPG key.

## Running parts on their own

From a clone of this repository:

```shell
brew bundle --file Brewfile   # install anything missing from the Brewfile
./macos.sh                    # re-apply macOS settings
./dock.sh --dry-run           # show which Dock apps were found, without changing anything
./dock.sh                     # reset the Dock to the list in dock.sh
```

## Keeping the Brewfile up to date

```shell
brew bundle check --file Brewfile --verbose   # list what's missing or outdated
brew bundle cleanup --file Brewfile           # list what's installed but not in the Brewfile (add --force to remove it)
brew bundle dump --file - --describe          # print everything currently installed, with descriptions
```
