#!/usr/bin/env bash
#set -euo pipefail

# Install Homebrew if missing
if ! command -v brew &>/dev/null; then
    echo "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

    # Initialize Homebrew for this script
    if [[ -x /opt/homebrew/bin/brew ]]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [[ -x /usr/local/bin/brew ]]; then
        eval "$(/usr/local/bin/brew shellenv)"
    fi
fi

# Packages to install
PACKAGES=(
    coreutils
    tree
    chezmoi
    dockutil
    mole
    exiftool
    mdcat
)

PACKAGES_MORE=(
    wget
    ffmpeg
    ffmpeg-full
    colima
    docker
    docker-buildx
    node # For npm
    openai/tools/tart
)

brew install "${PACKAGES[@]}"

echo "Done."

