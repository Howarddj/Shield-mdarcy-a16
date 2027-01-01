# KernelSU on the Shield builds

KernelSU v3.3.2 (version 32767) is built into the 6.12 kernel by
`patches/kernel/platform/kernel-6.12/vendor/nvidia/kernel/0003-*.patch`.
shield-mdarcy-aosp carries the same patch. Untested on a Shield.

## Build
`git pull`, then run the build script as usual. A full image is needed the first time.

## After flashing
1. Download the manager APK from https://github.com/tiann/KernelSU/releases/tag/v3.3.2
2. `adb install <apk>`
3. The manager has no TV launcher entry. Open it with
   `adb shell monkey -p me.weishu.kernelsu -c android.intent.category.LAUNCHER 1`
   A USB or Bluetooth mouse will likely be easier than the remote.
4. It should report KernelSU as working, version 32767. Reboot once.
5. To give adb shell root: Superuser tab, allow Shell, then `adb shell su -c id`.

## If a module causes a boot loop
Do not count on the volume-key safe mode on a Shield. Keep the build's recovery
and stock firmware to hand.
