#!/usr/bin/env python3
"""Sets the graphics values that gave this HP a picture and Metal 3.

    python graphics.py path/to/EFI/OC/config.plist

Keeps a copy as config.plist.before-graphics. Changes only the Intel graphics
entry and takes -igfxvesa out of boot-args.
"""
import os
import plistlib
import shutil
import sys

IGPU = "PciRoot(0x0)/Pci(0x2,0x0)"
NVRAM = "7C436110-AB2A-4BBB-A880-FE41995C9F82"
VALUES = {
    "AAPL,ig-platform-id": "00001B59",
    "device-id": "16590000",
    "framebuffer-patch-enable": "01000000",
    "framebuffer-stolenmem": "00003001",
    "framebuffer-fbmem": "00009000",
}

if len(sys.argv) != 2 or not os.path.isfile(sys.argv[1]):
    sys.exit(__doc__)
path = sys.argv[1]
try:
    with open(path, "rb") as f:
        config = plistlib.load(f)
    devices = config["DeviceProperties"]["Add"]
    boot = config["NVRAM"]["Add"][NVRAM]
except Exception:
    sys.exit("STOPPED: this is not an OpenCore config.plist. Nothing changed.")

old = devices.get(IGPU, {})
kept = {k: v for k, v in old.items() if k not in VALUES and not k.lstrip("#").startswith("framebuffer")}
devices[IGPU] = {**kept, **{k: bytes.fromhex(v) for k, v in VALUES.items()}}
boot["boot-args"] = " ".join(a for a in boot.get("boot-args", "").split() if a != "-igfxvesa")

copy = path + ".before-graphics"
if not os.path.exists(copy):
    shutil.copy2(path, copy)
with open(path + ".new", "wb") as f:
    plistlib.dump(config, f, sort_keys=False)
os.replace(path + ".new", path)
print("DONE. The old settings are in", os.path.basename(copy))
