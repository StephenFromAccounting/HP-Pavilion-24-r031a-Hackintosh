#!/bin/bash
# The Dock hides itself, then appears instantly when the mouse touches the edge.
#   bash instant-dock.sh         turn it on
#   bash instant-dock.sh undo    back to Apple's settings
if [ "$1" = undo ]; then
  for k in autohide autohide-delay autohide-time-modifier; do defaults delete com.apple.dock $k 2>/dev/null; done
  killall Dock
  echo "Back to normal."; exit 0
fi
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock autohide-delay -float 0
defaults write com.apple.dock autohide-time-modifier -float 0
killall Dock
echo "Done. For a very quick slide in place of instant, run:"
echo "defaults write com.apple.dock autohide-time-modifier -float 0.15; killall Dock"
