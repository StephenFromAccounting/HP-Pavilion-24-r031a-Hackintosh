#!/bin/bash
# Builds "Desktop Icons.app": an eye in the menu bar that shows or hides the desktop icons.
# Uses only tools that come with macOS.   bash desktop-icons.sh
set -euo pipefail
[ "$(uname)" = Darwin ] || { echo "Run this on the Mac."; exit 1; }

APP="$HOME/Applications/Desktop Icons.app"
PLIST="$APP/Contents/Info.plist"
SRC="$(mktemp -d)/main.applescript"
mkdir -p "$HOME/Applications"
# Close and replace an earlier copy of this app only
pkill -f "Desktop Icons.app/Contents/MacOS" 2>/dev/null || true
rm -rf "$APP"

cat > "$SRC" <<'APPLESCRIPT'
use AppleScript version "2.4"
use framework "Foundation"
use framework "AppKit"
use scripting additions

property statusItem : missing value
property toggleItem : missing value

on run
	my performSelectorOnMainThread:"setUpMenu:" withObject:(missing value) waitUntilDone:true
end run

on setUpMenu:sender
	set theMenu to current application's NSMenu's alloc()'s init()
	theMenu's setAutoenablesItems:false
	theMenu's setDelegate:me

	set toggleItem to current application's NSMenuItem's alloc()'s initWithTitle:"Hide Desktop Icons" action:"toggleIcons:" keyEquivalent:""
	toggleItem's setTarget:me
	theMenu's addItem:toggleItem

	theMenu's addItem:(current application's NSMenuItem's separatorItem())

	set quitItem to current application's NSMenuItem's alloc()'s initWithTitle:"Quit" action:"quitApp:" keyEquivalent:""
	quitItem's setTarget:me
	theMenu's addItem:quitItem

	set statusItem to current application's NSStatusBar's systemStatusBar()'s statusItemWithLength:(-1)
	statusItem's setMenu:theMenu
	my refreshMenu()
end setUpMenu:

-- Read macOS's real settings each time the menu opens
on menuNeedsUpdate:theMenu
	my refreshMenu()
end menuNeedsUpdate:

on iconsAreShown()
	set finderValue to do shell script "defaults read com.apple.finder CreateDesktop 2>/dev/null || echo 1"
	set hideValue to do shell script "defaults read com.apple.WindowManager StandardHideDesktopIcons 2>/dev/null || echo 0"
	if finderValue is in {"0", "false", "no"} then return false
	if hideValue is in {"1", "true", "yes"} then return false
	return true
end iconsAreShown

on refreshMenu()
	if my iconsAreShown() then
		toggleItem's setTitle:"Hide Desktop Icons"
		set symbolName to "eye"
	else
		toggleItem's setTitle:"Show Desktop Icons"
		set symbolName to "eye.slash"
	end if
	set theButton to statusItem's button()
	set theImage to current application's NSImage's imageWithSystemSymbolName:symbolName accessibilityDescription:"Desktop Icons"
	if theImage is missing value then
		theButton's setTitle:"Icons"
	else
		theImage's setTemplate:true
		theButton's setImage:theImage
	end if
end refreshMenu

on toggleIcons:sender
	if my iconsAreShown() then
		do shell script "defaults write com.apple.finder CreateDesktop -bool false; killall Finder || true"
	else
		do shell script "defaults write com.apple.finder CreateDesktop -bool true; defaults write com.apple.WindowManager StandardHideDesktopIcons -bool false; killall Finder || true"
	end if
	my refreshMenu()
end toggleIcons:

on quitApp:sender
	current application's NSStatusBar's systemStatusBar()'s removeStatusItem:statusItem
	set statusItem to missing value
	set toggleItem to missing value
	tell me to quit
end quitApp:
APPLESCRIPT

echo "Building..."
osacompile -s -o "$APP" "$SRC"
plutil -replace LSUIElement -bool true "$PLIST" # menu bar only, no Dock icon
plutil -replace CFBundleIdentifier -string "local.desktopicons" "$PLIST"
plutil -replace CFBundleName -string "Desktop Icons" "$PLIST"
codesign --force --deep --sign - "$APP" # editing Info.plist breaks the signature
open "$APP"
echo "Done. Look for the eye at the top right."
echo "To open it at login: System Settings > General > Login Items, click +, pick Desktop Icons from Applications in your home folder."
