#!/bin/sh
defaults write com.apple.screencapture location-screenshot ~/Downloads/Screenshots/
defaults write com.apple.screencapture type jpg
killall SystemUIServer
