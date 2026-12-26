# Setup, in the order that works

[Back to the main page](README.md) · [Errors and fixes](ERRORS.md)

**This erases the drive you put macOS on.** On mine, Windows went. Back up first.

You need a 32 GB USB, a wired keyboard and mouse, and a second PC to edit the USB on once Windows is gone from the HP.

## 1. Build the boot files (on the HP, in Windows)

1. Put [Ventoy](https://github.com/ventoy/Ventoy/releases) on the USB, formatted FAT32, and keep its name **VENTOY**. This erases the USB.
2. Download [OpCore Simplify](https://github.com/lzhoang2801/OpCore-Simplify) and run `OpCore-Simplify.bat` **on the HP**, so it reads the right hardware.
3. Choose **1**, then **E**, to scan the machine.
4. Choose macOS **24** (Sequoia). Leaving it blank picked Ventura.
5. Choose **5** and set the model to **iMac19,1**. It starts on iMac18,1, which stops at Ventura.
6. Choose **6** to build.
7. From the EFI folder it makes, copy `OC` to `EFI/OC` on the USB. Copy `BOOT/BOOTx64.efi` to a new `MENU` folder and rename it `1 macOS (OpenCore).efi`, so Ventoy lists it.

Certificate error? [Fix 1](ERRORS.md#1-opcore-simplify-certificate_verify_failed).

## 2. Turn on basic graphics

Without this, my screen went black before the installer appeared.

In `EFI/OC/config.plist`, add `-igfxvesa` to the end of `boot-args`. It comes off again in step 6.

## 3. Get the full installer

The HP has no internet in recovery unless a cable is plugged in. The full download avoids that.

```powershell
powershell -ExecutionPolicy Bypass -File get-macos.ps1
```

[`get-macos.ps1`](scripts/get-macos.ps1) downloads 15.7.9 (15.7 GB) from Apple, splits it so it fits on FAT32, and copies it to the VENTOY USB. If it stops, run it again and it carries on.

You also need macOS recovery to start from. With Python, run this from OpenCore's `Utilities/macrecovery` folder:

```
py macrecovery.py -b Mac-937A206F2EE63C01 -m 00000000000000000 download
```

Copy the `.dmg` and `.chunklist` it downloads into a folder called `com.apple.recovery.boot` on the USB. [Dortania's guide](https://dortania.github.io/OpenCore-Install-Guide/installer-guide/windows-install.html) has pictures.

## 4. BIOS

1. If BitLocker is on, save your recovery key first.
2. Tap **Esc** at power-on, then **F10**.
3. Go to **Security > Secure Boot Configuration**. Set **Secure Boot** to **Disable**, and leave **Legacy Support** disabled.
4. Save. If it shows a code on the next start, type it in.

## 5. Install

1. Tap **Esc**, then **F9**, and pick the USB. In Ventoy, choose **1 macOS (OpenCore)**.
2. In OpenCore, press **Space** to show the hidden entries, then pick the one marked **(dmg)**.
3. Wait up to 15 minutes. Repeating `AbortCommands Port 3` lines are fine.
4. Open **Disk Utility > View > Show All Devices**. Check the drive's name and size twice, then erase it as `macOS`, **APFS**, **GUID Partition Map**.
5. In Disk Utility, click **VENTOY** and note its **Device**, such as `disk4s1`.
6. Close Disk Utility, open **Utilities > Terminal**, and type these with your own device name:

```bash
mkdir /Volumes/V
/sbin/mount_msdos /dev/disk4s1 /Volumes/V
bash /Volumes/V/MACSETUP/go.sh
```

7. Answer: **y** if it warns about required info, **Fully expand InstallAssistant.pkg**, the **macOS** volume, **2** for Copy, then **y**.
8. Leave Terminal open and wait. Nothing moves for up to 30 minutes, then the installer opens.
9. After each restart, start from the USB again and pick **macOS Installer**, then **macOS**.

## 6. Real graphics

Shut down, open the USB on a PC with Python, and run:

```
python graphics.py E:\EFI\OC\config.plist
```

[`graphics.py`](scripts/graphics.py) sets the five values that worked, removes `-igfxvesa` and keeps a copy of the old file. **Keep a second USB or folder with the old settings** until you've seen it work.

Then check in Terminal. You want `1536 MB` and `Metal 3`:

```bash
system_profiler SPDisplaysDataType
```

## 7. Boot without the USB

Open the EFI partition of the macOS drive and put two things on it: the USB's `EFI/OC` folder, and `BOOTx64.efi` in `EFI/BOOT`. Set **Misc > Boot > ShowPicker** to `false` to go straight into macOS. Hold **0** at power-on to get the menu back. [More on the boot loader, and hiding the start-up text](BOOT.md).

Keep the USB. It's your way back in.

## 8. Wi-Fi

The Feixiao driver (`rtw88.kext`) goes in with OpCore Simplify's build. It needs its own control tool.

1. Download [Feixiao](https://github.com/JoMei9019-real/Feixiao/releases) and unzip it in Downloads.
2. Install [TRCC](https://github.com/StephenFromAccounting/TRCC-Top-Right-Corner-Corrector). It finds the control tool in Downloads.
3. Pick your network from TRCC's icon at the top right.

Get both files onto the HP with a USB if it's not online yet.

## 9. Bluetooth

1. Add these to `EFI/OC/Kexts`, and to `config.plist` in **this order**: `Lilu`, `RealtekBluetoothFirmware`, `BlueToolFixup`, `RealtekBTPatcher`.
2. Add `rtbtidle=0` to `boot-args`.
3. Under NVRAM `7C436110-AB2A-4BBB-A880-FE41995C9F82`, add `bluetoothExternalDongleFailed` = `00` (Data) and `bluetoothInternalControllerInfo` = 14 bytes of `00` (Data).
4. Restart. If it's still off, use [fix 10](ERRORS.md#10-bluetooth-is-stuck-off).

## 10. Brightness, touch, snapping and the Dock

**Brightness:** run `sudo bash brightness.sh` from the [brightness folder](scripts/brightness), then restart.

**Touch:** install [TouchRelay](https://github.com/fpt-duongtx/touchrelay/releases). macOS blocks it the first time: click **Done**, then **System Settings > Privacy & Security > Open Anyway**. Turn on **Input Monitoring** and **Accessibility** for it, then open it again.

**Snapping:** install [Rectangle](https://github.com/rxhanson/Rectangle/releases) and allow **Accessibility**. Drag a window to a side for half, a corner for a quarter, or the top for full.

**Instant Dock:**

```bash
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock autohide-delay -float 0
defaults write com.apple.dock autohide-time-modifier -float 0
killall Dock
```

To undo it, run [`instant-dock.sh undo`](scripts/instant-dock.sh).

**The eye:** shows or hides the desktop icons from the menu bar.

```bash
curl -fsSL https://raw.githubusercontent.com/StephenFromAccounting/HP-Pavilion-24-r031a-Hackintosh/main/scripts/desktop-icons.sh -o /tmp/desktop-icons.sh && bash /tmp/desktop-icons.sh
```

## 11. HP Files

Install [HP Files](https://github.com/StephenFromAccounting/HP-Files), the file manager.

## 12. Stop updates breaking it

**System Settings > General > Software Update**, click the **ⓘ** beside **Automatic Updates** and turn everything off. This also stops security updates, so don't use this machine for anything sensitive.
