# The boot loader, quiet start-up and the disc drive

[Back to the main page](README.md) · [Setup steps](SETUP.md) · [Errors and fixes](ERRORS.md)

## What happens when it turns on

| Starting from | Order |
|---|---|
| The USB | HP logo → Ventoy menu → OpenCore menu → macOS |
| The macOS drive, once set up | HP logo → macOS |

**OpenCore** is the boot loader. It tells macOS it's on an iMac19,1, loads the drivers and applies the graphics fix, then starts macOS. **Ventoy** is only the menu on the USB. There's no need for rEFInd, because it would be one more menu in front of OpenCore.

Everything below is in `EFI/OC/config.plist`. Copy that file somewhere safe before you change it, and keep the USB as your way back in.

## Go straight into macOS

| Setting | Value | What it does |
|---|---|---|
| `Misc > Boot > ShowPicker` | `false` | Skips OpenCore's menu |
| `Misc > Boot > PollAppleHotKeys` | `true` | Lets you hold a key to get the menu back |
| `Misc > Boot > LauncherOption` | `Full` | Adds OpenCore to the HP's own boot list |

**To see the menu again, hold 0** while it starts. I use 0 because **Esc** opens HP's own menu.

With the EFI partition open, this sets the first two:

```bash
C=/Volumes/EFI/EFI/OC/config.plist
cp "$C" ~/Desktop/config-backup.plist
/usr/libexec/PlistBuddy -c "Set :Misc:Boot:ShowPicker false" -c "Set :Misc:Boot:PollAppleHotKeys true" "$C"
```

## Hide the scrolling text (verbose)

The wall of text is there because of one word, `-v`, in `boot-args`. Take it out and you get the Apple logo and a loading bar.

| | boot-args |
|---|---|
| With text | `-v debug=0x100 keepsyms=1` |
| Mine now | `debug=0x100 keepsyms=1 rtbtidle=0` |

- **Only take out `-v`.** `rtbtidle=0` is there for Bluetooth, and the other two help if macOS crashes.
- **Leave `-v` in while you're setting up.** The text is how you see what's wrong. My spare USB entry still has it on.
- A few lines can still flash up before the logo. That's normal.

## The disc drive problem

**What you see:** this, over and over, on **Port 3**, while macOS starts.

```
[AHCI][PRT] AbortCommands ... Port 3
```

**What it is:** most likely the DVD drive not answering macOS properly. Others with this error lost it when they unplugged theirs. I haven't unplugged mine, so I can't prove it here.

**Does it stop macOS?** No. Mine installed and starts with the drive connected. Hiding the text hides the message, but doesn't fix it.

| Option | Verdict |
|---|---|
| Leave it | What I do. It works |
| Unplug the DVD drive's cable inside | The surest fix. The drive can stay in the case |
| Hide its port in the BIOS, under **Security > Device Security** | Only if your BIOS has it. Hide the wrong port and macOS won't start until you change it back |
| Block the port from OpenCore | I couldn't find a patch that works |
| Turn off macOS's SATA driver | **Don't.** The macOS drive uses it too |

An NVMe drive for macOS would get around it, because NVMe doesn't use the SATA driver. I haven't tried one in this machine.

## Fast booting

**Fast Boot in the BIOS and starting up fast are two different things.**

- **BIOS Fast Boot: turn it off** if your BIOS shows it. [OpenCore's guide](https://dortania.github.io/OpenCore-Install-Guide/config.plist/kaby-lake.html) says to, along with Secure Boot.
- **If you still have Windows too, turn off its Fast Startup.** The Bluetooth driver's notes ask for that on some HPs.

**What makes the start quicker:**

1. Boot from the macOS drive, not the USB. That skips Ventoy and the slow USB.
2. Skip OpenCore's menu, as above. Mine used to wait 5 seconds.
3. Keep macOS on the SSD, not the 1 TB hard drive.

Unplugging the DVD drive might also save time, but I haven't timed it. Hiding the text only makes it look cleaner.
