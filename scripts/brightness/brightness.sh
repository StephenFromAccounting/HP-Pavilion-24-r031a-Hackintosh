#!/bin/bash
# Adds the backlight file to OpenCore on the macOS drive, or on the VENTOY USB.
#   sudo bash brightness.sh         add it (keeps a copy of the old settings)
#   sudo bash brightness.sh undo    put the old settings back
export COPYFILE_DISABLE=1 LC_ALL=C
R="$(cd "$(dirname "$0")" && pwd)"
PB="${PB:-/usr/libexec/PlistBuddy}"
USB="${USB:-/Volumes/VENTOY}"
none="Your boot settings were not changed."
esp=""
end() { [ -n "$esp" ] && { sync; diskutil unmount "$esp" >/dev/null 2>&1; }; }
trap end EXIT
stop() { echo "STOPPED: $*"; exit 1; }
info() { diskutil info "$1" | awk -F': *' -v k="$2" '{t=$1; gsub(/^ +| +$/,"",t)} t==k{print $2; exit}'; }
case "$1" in "" | undo) ;; *) stop "Unknown option: $1" ;; esac
[ "$(id -u)" = 0 ] || stop "Run this with sudo. $none"

store="$(info / 'APFS Physical Store')"
E=""
case "$store" in disk[0-9]*s[0-9]*)
  e="$(diskutil list "$(echo "$store" | sed -E 's/s[0-9]+$//')" | awk '$2=="EFI"{print $NF; exit}')"
  if [ -n "$e" ] && diskutil mount "$e" >/dev/null 2>&1; then
    esp="$e"
    m="$(info "$e" 'Mount Point')"
    [ -n "$m" ] && [ -f "$m/EFI/OC/config.plist" ] && [ -f "$m/EFI/OC/OpenCore.efi" ] && E="$m/EFI/OC"
  fi ;;
esac
[ -z "$E" ] && [ -f "$USB/EFI/OC/config.plist" ] && E="$USB/EFI/OC"
[ -n "$E" ] || stop "No OpenCore files found. $none"
C="$E/config.plist"
B="$E/config-before-brightness.plist"
echo "Boot files: $E"

if [ "$1" = undo ]; then
  [ -f "$B" ] || stop "There is no earlier copy to go back to. $none"
  cp "$B" "$C.new" && mv -f "$C.new" "$C" || stop "Could not put the old settings back."
  echo "DONE. The old settings are back. Restart."; exit 0
fi

n=0
while "$PB" -c "Print :ACPI:Add:$n" "$C" >/dev/null 2>&1; do
  p="$("$PB" -c "Print :ACPI:Add:$n:Path" "$C" 2>/dev/null)"
  case "$p" in *PNLF*) stop "A backlight file ($p) is already there. $none" ;; esac
  n=$((n + 1))
done
[ "$n" -gt 0 ] || stop "Could not read the boot settings. $none"
cp "$R/SSDT-PNLF.aml" "$E/ACPI/" && cmp -s "$R/SSDT-PNLF.aml" "$E/ACPI/SSDT-PNLF.aml" || stop "The backlight file did not copy. $none"
cp "$C" "$C.new" && "$PB" -c "Add :ACPI:Add:$n dict" -c "Add :ACPI:Add:$n:Comment string HP brightness" -c "Add :ACPI:Add:$n:Enabled bool true" -c "Add :ACPI:Add:$n:Path string SSDT-PNLF.aml" "$C.new" >/dev/null &&
  [ "$("$PB" -c "Print :ACPI:Add:$n:Path" "$C.new")" = SSDT-PNLF.aml ] && plutil -lint "$C.new" >/dev/null || { rm -f "$C.new"; stop "Could not edit the boot settings. $none"; }
cp "$C" "$B" && cmp -s "$C" "$B" && mv -f "$C.new" "$C" || { rm -f "$C.new"; stop "Could not save the new settings. $none"; }
echo "DONE. Restart, then try the brightness slider."
