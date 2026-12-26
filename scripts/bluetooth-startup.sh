#!/bin/bash
# Turns the HP's Realtek Bluetooth back on at every startup, only when it needs it.
#   sudo bash bluetooth-startup.sh         install
#   sudo bash bluetooth-startup.sh undo    remove
# macOS can mark the chip as failed before its firmware has loaded. This clears the
# mark and restarts macOS's Bluetooth service. Log: /var/log/hp-bt-fix.log
R="${ROOT:-}"
FIX="$R/usr/local/bin/hp-bt-fix"
JOB="$R/Library/LaunchDaemons/local.hp-bt-fix.plist"
[ "$(id -u)" = 0 ] || { echo "STOPPED: run it with sudo."; exit 1; }
launchctl bootout system/local.hp-bt-fix 2>/dev/null
if [ "$1" = undo ]; then
  rm -f "$FIX" "$JOB"
  echo "Removed."; exit 0
fi
mkdir -p "$(dirname "$FIX")" "$(dirname "$JOB")"
cat >"$FIX" <<'F'
#!/bin/bash
[ "$(id -u)" = 0 ] || { echo "Run it with sudo."; exit 1; }
ok() { system_profiler SPBluetoothDataType 2>/dev/null | grep -q THIRD_PARTY_DONGLE; }
sleep "${WAIT:-20}"
for try in 1 2 3 4; do
  ok && { echo "$(date) Bluetooth OK"; exit 0; }
  echo "$(date) try $try: clearing the failed mark"
  nvram bluetoothExternalDongleFailed=%00
  pkill bluetoothd
  sleep "${WAIT:-25}"
done
ok && { echo "$(date) Bluetooth OK"; exit 0; }
echo "$(date) still off after 4 tries"; exit 1
F
cat >"$JOB" <<'P'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>Label</key><string>local.hp-bt-fix</string>
<key>ProgramArguments</key><array><string>/usr/local/bin/hp-bt-fix</string></array>
<key>RunAtLoad</key><true/>
<key>StandardOutPath</key><string>/var/log/hp-bt-fix.log</string>
<key>StandardErrorPath</key><string>/var/log/hp-bt-fix.log</string>
</dict></plist>
P
chmod 755 "$FIX"; chmod 644 "$JOB"
[ -n "$R" ] || chown root:wheel "$FIX" "$JOB"
launchctl bootstrap system "$JOB" && echo "DONE. Restart, wait two minutes, then check: cat /var/log/hp-bt-fix.log" || { echo "STOPPED: macOS did not accept the startup job."; exit 1; }
