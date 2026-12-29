# First flash and first test: Shield TV Pro 2019 (mdarcy)
Nothing here has been tried on a device. The flashing flow follows LineageOS's pages for its
official 22.2 builds (wiki.lineageos.org/devices/foster/install/variant1/ and /devices/mdarcy/install/).
Our 23.2 build may differ, especially the DTB.

## Before touching it
1. Boot stock once and check video, audio, network, remote and controller all work.
2. Download NVIDIA's stock recovery image for the Shield TV Pro 2019 (developer.nvidia.com/shield-open-source)
   and keep it, with its instructions, on your PC.
3. Unlocking erases the device.

## Flash
1. Enable USB debugging, then `adb reboot bootloader`; `fastboot devices`; `fastboot oem unlock`.
2. `fastboot flash recovery recovery.img` (from your build).
3. The official pages do not cover a 6.12 build's DTB. A user report for older releases flashed
   `fastboot flash dtb mdarcy.dtb.img`; expect to need it, as the kernel fix lives in the DTB.
4. Enter recovery (controller plugged in, hold A+B while powering, choose "Boot recovery kernel").
   Do not boot the old system first.
5. In recovery: Factory reset > Format data; Apply update > Apply from ADB; `adb sideload <zip>`.

## Test
1. Developer options: enable USB debugging and Rooted debugging.
2. Unzip shield-test.zip on the PC and run `./run-tests.sh`. Send back the results file.

## Testing the HDR patch (branch shield-hdr, separate build)
Android will not use it (HDR.md). Check with `modetest -M tegra -c` that the HDMI connector lists
`HDR_OUTPUT_METADATA` and `Colorspace`.
