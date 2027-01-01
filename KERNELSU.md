# KernelSU on the Shield builds

KernelSU v3.3.2 is built into the kernel by default (`patches-ksu/`). Build with `SHIELD_KSU=0 ./build-shield-a16.sh` to leave it out.
shield-mdarcy-aosp carries the same patches. The manager is our TV fork,
https://github.com/Howarddj/KernelSU (branch `tv`). Nothing here has run on a Shield.

## Order matters
The kernel only trusts a manager signed with one certificate, so build the manager first.

    sudo pacman -S --needed base-devel clang git curl unzip openssl rustup jdk21-openjdk
    git clone -b tv https://github.com/Howarddj/KernelSU.git ksu-tv
    cd ksu-tv && ./build-manager.sh

It makes a signing key in `~/.config/shield-ksu/` (back it up, never commit it) and writes
`manager.mk` there. Then `git pull` and run the ROM build script as usual; it says
"KernelSU: trusting your manager". Without that file only the official manager is trusted.

## Install
After flashing: `adb install -r <the APK build-manager.sh prints>`. It appears in the TV app row.
Open it, check KernelSU is reported working, then reboot once.

## Manager in the ROM
Run `build-manager.sh` before building the ROM. The script then finds
`~/.config/shield-ksu/manager.apk` and `manager.mk` and adds the app to the ROM (`ksu-manager/`).
The kernel only accepts a manager under `/data/app`, so it is not a system app: an init job runs
`pm install` after boot, and again if you uninstall it or flash a ROM with a different copy.
Untested on hardware.

## Safe mode (disables all modules)
- **Automatic (ours):** after 3 boots in a row that never finish, the next runs in safe mode.
  Power-cycle a stuck Shield three times, then let the fourth boot run. Interrupting three healthy
  boots also triggers it. It lives in `ksud`, so it works once the manager has been opened.
- **USB keyboard:** press its volume-down key 3 or more times while booting (KernelSU's own method;
  whether the keyboard is ready early enough on a Shield is untested).
- **adb:** `adb shell setprop persist.sys.safemode 1`, reboot; set it to 0 to leave.
- **Recovery:** with adb in recovery and /data readable,
  `adb shell touch /data/adb/modules/<id>/disable`.

Limit: the automatic guard counts from the post-fs-data stage. A module that hangs the boot
earlier than that (early SELinux rules) is not caught; use the keyboard or recovery.

## Other ways considered
| Method | Verdict |
|---|---|
| Remote or controller buttons | Bluetooth is not up that early |
| HDMI-CEC volume keys | TVs normally keep volume to themselves |
| A flag file on a USB stick | storage is mounted too late and needs new code in early boot |
| Kernel command line flag | needs fastboot and a patched kernel; reflashing is no easier |
