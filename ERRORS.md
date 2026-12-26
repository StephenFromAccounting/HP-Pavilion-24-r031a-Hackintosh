# Errors and fixes

Everything that went wrong on the HP Pavilion 24-r031a. [Back to the main page](README.md) · [Setup steps](SETUP.md)

| # | What you see | Fixed? |
|---|---|---|
| 1 | [OpCore Simplify: `CERTIFICATE_VERIFY_FAILED`](#1-opcore-simplify-certificate_verify_failed) | Yes |
| 2 | [OpenCore only shows Windows](#2-opencore-only-shows-windows) | Yes |
| 3 | [`[AHCI] AbortCommands` on Port 3, over and over](#3-ahci-abortcommands-on-port-3) | Harmless |
| 4 | [Black screen before the installer](#4-black-screen-before-the-installer) | Yes |
| 5 | [Graphics driver missing after the install](#5-graphics-driver-missing-after-the-install) | Yes |
| 6 | [No internet in the installer](#6-no-internet-in-the-installer) | Yes |
| 7 | [The USB doesn't open in recovery](#7-the-usb-doesnt-open-in-recovery) | Yes |
| 8 | [UnPlugged: could not extract required info](#8-unplugged-could-not-extract-required-info) | Yes |
| 9 | [Apple's Wi-Fi menu is empty](#9-apples-wi-fi-menu-is-empty) | Worked around |
| 10 | [Bluetooth is stuck off](#10-bluetooth-is-stuck-off) | Yes |
| 11 | [App Store sign-in: unknown error](#11-app-store-sign-in-unknown-error) | Yes |
| 12 | [Wi-Fi drops out now and then](#12-wi-fi-drops-out-now-and-then) | **Cause not found** |
| 13 | [The brightness slider does nothing](#13-the-brightness-slider-does-nothing) | Yes |
| 14 | [Desktop icons vanish](#14-desktop-icons-vanish) | Yes |

## 1. OpCore Simplify: CERTIFICATE_VERIFY_FAILED

**Cause:** Windows only adds some web certificates when a browser needs them, and Python couldn't see the one GitHub uses.

**Fix:** paste this into PowerShell, then run OpCore Simplify again.

```powershell
'https://github.com','https://raw.githubusercontent.com' | ForEach-Object { Invoke-WebRequest $_ -UseBasicParsing | Out-Null }
```

## 2. OpenCore only shows Windows

**Cause:** the installer is hidden by default.

**Fix:** press **Space** in the OpenCore menu, then pick the entry marked **(dmg)**.

## 3. [AHCI] AbortCommands on Port 3

**Cause:** most likely the DVD drive. I didn't unplug it to prove that.

**Fix:** leave it. macOS starts and installs with the messages scrolling. Don't go hiding SATA ports in the BIOS, because the macOS drive is on the same controller. [All the options, and which ones to avoid](BOOT.md#the-disc-drive-problem).

## 4. Black screen before the installer

**Cause:** the graphics driver starts with settings made for a desktop with a separate monitor (`AAPL,ig-platform-id` `00001259`). This screen is wired like a laptop's.

**Fix for installing:** add `-igfxvesa` to `boot-args`. It turns graphics acceleration off, so it's slow but you get a picture.

**Then do number 5.** Plugging in an HDMI monitor didn't help.

## 5. Graphics driver missing after the install

**What you see:** choppy windows, a few MB of graphics memory and no Metal.

**Cause:** `-igfxvesa` is still on from number 4.

**Fix:** remove it, and set these under `DeviceProperties > Add > PciRoot(0x0)/Pci(0x2,0x0)`. [`graphics.py`](scripts/graphics.py) does both.

| Key | Value (hex) | As base64 |
|---|---|---|
| `AAPL,ig-platform-id` | `00001B59` | `AAAbWQ==` |
| `device-id` | `16590000` | `FlkAAA==` |
| `framebuffer-patch-enable` | `01000000` | `AQAAAA==` |
| `framebuffer-stolenmem` | `00003001` | `AAAwAQ==` |
| `framebuffer-fbmem` | `00009000` | `AACQAA==` |

They come from a working [HP Pavilion 24-b212d](https://github.com/sealfx/HP-Pavilion-24-b212d-Z8G27AA-AKL-AIO), which has the same graphics and screen size.

**Result:** `Intel HD Graphics 630`, `1536 MB`, `Metal 3`, 1920 × 1080 at 60 Hz, connection type Internal.

## 6. No internet in the installer

**What failed:** the Wi-Fi card, because its driver has no menu in recovery, and USB tethering from a Samsung phone. Samsung uses RNDIS, which macOS has no driver for.

**Fix:** install offline. [`get-macos.ps1`](scripts/get-macos.ps1) downloads the full installer in 512 MB pieces, because FAT32 can't hold a file over 4 GB. `go.sh` joins them again and starts UnPlugged. A network cable to the router is the other way.

## 7. The USB doesn't open in recovery

**Fix:** open it by hand. Get the device name from Disk Utility first; mine was `disk4s1`.

```bash
mkdir /Volumes/V
/sbin/mount_msdos /dev/disk4s1 /Volumes/V
```

The number can change after a restart, so check it each time.

## 8. UnPlugged: could not extract required info

**Fix:** type **y** and carry on. Then choose **Fully expand InstallAssistant.pkg**, not the option that uses recovery's own older installer.

## 9. Apple's Wi-Fi menu is empty

**Cause:** Feixiao shows up to macOS as a network cable, so Apple's Wi-Fi menu and settings can't control it. They'll say Wi-Fi is off even when you're online.

**Fix:** use the driver's own tool, `rtw88ctl`, or [TRCC](https://github.com/StephenFromAccounting/TRCC-Top-Right-Corner-Corrector), which puts a proper menu on top of it and reconnects at startup.

## 10. Bluetooth is stuck off

**What you see:** the drivers load, but System Settings says off, and the chip shows as `BCM_4350C2` with no address.

**Cause:** macOS marked the chip as failed (`bluetoothExternalDongleFailed` = `%01`). My best guess is that it looked before the firmware had loaded.

**Fix:**

```bash
sudo nvram bluetoothExternalDongleFailed=%00
sudo pkill bluetoothd
```

Wait 25 seconds, then check. You want `THIRD_PARTY_DONGLE`:

```bash
system_profiler SPBluetoothDataType | grep -E "State|Chipset"
```

If it comes back after a restart, [`bluetooth-startup.sh`](scripts/bluetooth-startup.sh) does this at every startup, only when it's needed. The two commands fixed it on the HP. The startup script has only been tested with stand-in commands so far.

## 11. App Store sign-in: unknown error

**Fixed: signing in works now.** The Hackintosh side passed every check, so nothing in the boot files needed changing for it:

| Check | Result |
|---|---|
| `sysctl -n kern.hv_vmm_present` | `0`, so macOS doesn't think it's a virtual machine |
| Model and serial | `iMac19,1`, valid format |
| `en0` built-in | Yes |
| Clock and internet | Right, and Apple's site answers |

If yours passes these too, test the account itself: sign in at [account.apple.com](https://account.apple.com) in Safari, accept anything it asks for, and reset the password at [iforgot.apple.com](https://iforgot.apple.com) if it's refused. Then try the App Store again. Don't keep retrying, because Apple can lock the account for a while.

## 12. Wi-Fi drops out now and then

**Cause not found yet.** Wi-Fi and Bluetooth share one card, so they may be getting in each other's way. The driver doesn't always reconnect by itself. TRCC does that part.

## 13. The brightness slider does nothing

**Cause:** OpCore Simplify adds the backlight file for laptops only, and this screen is wired like a laptop's.

**Fix:** add `SSDT-PNLF.aml` to OpenCore. Download the [brightness folder](scripts/brightness), then run this from inside it and restart:

```bash
sudo bash brightness.sh
```

It keeps a copy of your old settings. `sudo bash brightness.sh undo` puts them back.

## 14. Desktop icons vanish

**What you see:** an empty desktop, though the files are still in the Desktop folder. It happened to me more than once.

**Cause:** macOS has two separate switches that hide desktop icons, and either one can get turned off. I never found out what flips them.

**Fix:** install my **Desktop Icons** app, the eye in the menu bar.

```bash
curl -fsSL https://raw.githubusercontent.com/StephenFromAccounting/HP-Pavilion-24-r031a-Hackintosh/main/scripts/desktop-icons.sh -o /tmp/desktop-icons.sh && bash /tmp/desktop-icons.sh
```

It reads both switches each time you open its menu, so it offers **Hide** or **Show** to match what macOS has really done. **Show** turns both back on. It restarts Finder, so the desktop blinks. It never moves or deletes files.
