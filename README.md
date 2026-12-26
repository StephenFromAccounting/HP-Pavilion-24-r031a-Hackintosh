# My Custom Setup: Full Fat Big Boy AIO

**HP Pavilion All-in-One 24-r031a running macOS Sequoia 15.7.9.** This is the whole build: what works, every error I hit, how each one was fixed, and the steps in the order that works.

**[Web page](https://stephenfromaccounting.github.io/HP-Pavilion-24-r031a-Hackintosh/)** · **[Setup steps](SETUP.md)** · **[Errors and fixes](ERRORS.md)** · **[Boot loader and quiet start-up](BOOT.md)**

![HP Files, my file manager, running a right-click menu](docs/img/hp-files.jpg)

## The machine

| Part | What's in it |
|---|---|
| Model | HP Pavilion All-in-One **24-r031a**, board **838B** |
| Processor | Intel Core i3-7100T, 3.4 GHz |
| Graphics | Intel HD Graphics 630 |
| Memory | 8 GB ([Crucial](https://uk.crucial.com/compatible-upgrade-for/hp/pavilion-24-r031a-all-in-one) lists 2 slots, 32 GB max) |
| Screen | 23.8" touchscreen, 1920 × 1080 |
| Disc drive | DVD, [see the Port 3 messages](BOOT.md#the-disc-drive-problem) |
| macOS drive | 128 GB SanDisk SD9SN8W, M.2 SATA |
| Second drive | 1 TB Seagate ST1000DM003 |
| Wi-Fi and Bluetooth | Realtek RTL8822BE (Bluetooth is USB `0bda:b00b`) |
| Ethernet | Realtek PCIe GbE |
| macOS | Sequoia 15.7.9 (24G830), set up as `iMac19,1` |
| Boot loader | OpenCore, built with OpCore Simplify |

## What works

| Part | Status | How |
|---|---|---|
| Graphics | ✅ Metal 3, 1536 MB | [Five values in config.plist](ERRORS.md#5-graphics-driver-missing-after-the-install) |
| Wi-Fi | ✅ 2.4 and 5 GHz | Feixiao driver, controlled by [TRCC](https://github.com/StephenFromAccounting/TRCC-Top-Right-Corner-Corrector) |
| Bluetooth | ✅ after a fix | [Clear macOS's "failed" mark](ERRORS.md#10-bluetooth-is-stuck-off) |
| Sound | ✅ Shows as Internal Speakers | Comes with OpCore Simplify's build |
| Brightness | ✅ | [Backlight file for OpenCore](ERRORS.md#13-the-brightness-slider-does-nothing) |
| Start-up | ✅ Straight into macOS, no menu or text | [How it's set](BOOT.md) |
| Touchscreen | ✅ | [TouchRelay](https://github.com/fpt-duongtx/touchrelay) |
| Apple's Wi-Fi menu | ❌ | It can't see this driver, so TRCC replaces it |
| Apple account sign-in | ✅ | [What to check if yours fails](ERRORS.md#11-app-store-sign-in-unknown-error) |
| Ethernet | ⚠️ Shows up | Not tried with a cable |
| Sleep | ⚠️ Not tested | |

## My menu bar

![My menu bar: eye, Rectangle, TouchRelay, hidden icons arrow, Wi-Fi, sound, Control Centre, clock and Show Desktop strip](docs/img/menu-bar.png)

<img src="docs/img/trcc.jpg" width="300" align="right" alt="The TRCC popup">

The taskbar corner I made, from left to right:

- **Eye:** shows or hides the desktop icons
- **Window with dots:** Rectangle, for snapping
- **Hand:** TouchRelay, for the touchscreen
- **Arrow:** TRCC's hidden icons. Click it and the rest slide away
- **Wi-Fi and sound:** TRCC's own icons
- **Control Centre icon:** opens TRCC's popup, pictured, in place of Apple's
- **Strip after the clock:** Show Desktop, like Windows

<br clear="right">

## My apps

| | App | What it's for |
|---|---|---|
| <img src="docs/img/hp-files-icon.png" width="48"> | **[HP Files](https://github.com/StephenFromAccounting/HP-Files)** | File manager laid out like Windows 11, with Mac names, tags and Quick Look |
| <img src="docs/img/trcc-icon.png" width="48"> | **[TRCC](https://github.com/StephenFromAccounting/TRCC-Top-Right-Corner-Corrector)** (Top Right Corner Corrector) | Wi-Fi, Bluetooth, sound, equaliser, display and hidden icons in one menu bar popup |
| 👁 | **[Desktop Icons](scripts/desktop-icons.sh)** | The eye. Shows or hides the desktop icons, and brings them back when macOS hides them by itself |

## Everything else on it

| Tool | What I use it for |
|---|---|
| [TouchRelay](https://github.com/fpt-duongtx/touchrelay) | Makes the touchscreen tap, drag, scroll and pinch |
| [Rectangle](https://github.com/rxhanson/Rectangle) | Window snapping: drag a window to an edge or corner |
| [Instant Dock](scripts/instant-dock.sh) | The Dock hides, then appears with no delay |

## No ready-made EFI here

An EFI holds a serial number made for one machine. Sharing it means two Macs with the same serial, so build your own with [the steps](SETUP.md). It takes a few minutes.

Apple's licence only covers macOS on Apple-branded computers. This is a hobby build for one machine.

## Credits

[OpenCore](https://github.com/acidanthera/OpenCorePkg) and [BlueToolFixup](https://github.com/acidanthera/BrcmPatchRAM) by Acidanthera · [OpCore Simplify](https://github.com/lzhoang2801/OpCore-Simplify) by lzhoang2801 · [UnPlugged](https://github.com/corpnewt/UnPlugged) by corpnewt · [Feixiao](https://github.com/JoMei9019-real/Feixiao) by JoMei9019-real · [RealtekBluetoothFirmware](https://github.com/Nguyen12345tt/RealtekBluetoothFirmware) by Nguyen12345tt · [Ventoy](https://github.com/ventoy/Ventoy) · graphics values from [sealfx's HP 24-b212d](https://github.com/sealfx/HP-Pavilion-24-b212d-Z8G27AA-AKL-AIO)

Apps, scripts and guide made with Claude. [MIT licence](LICENSE): use it, change it, share it, keep the credit.
