# Hardware video decode (Codec2): take-over notes
**Status: wired into the build script. Never compiled in an Android tree, never run on a Shield.**

## What is used
| Part | Source (pinned in codec2/shield-codec2.xml) |
|---|---|
| Codec2 service | ThaMichie/android_external_ffmpeg_codec2 bab6775 |
| FFmpeg 9.0.2 with envideo hwaccels | ThaMichie/android_external_ffmpeg 09e2b22 |
| envideo (talks to TegraDRM) | ThaMichie/Envideo 9beb69d, originally averne's |
| Device wiring | codec2/media-c2-hal_ffmpeg, from LineageOS 24.0 plus ThaMichie's additions |

ThaMichie reports NVDEC decode working through this on a Pixel C (Tegra X1), LineageOS 24.0, kernel 6.18.
We take only the video userspace, not their kernel. Their README warns against installing their *builds* on a Shield.
This replaces our own FFmpeg port (shield-a16-nvdec/ffmpeg-tegradrm) in the image.

## Build (on the Arch PC)
    git clone https://github.com/Howarddj/Shield-mdarcy-a16 && cd Shield-mdarcy-a16
    SHIELD_ONLY=codec2 ./build-shield-a16.sh     # sync, then build only the codec package
    ./build-shield-a16.sh                        # full image
`SHIELD_ONLY` still needs the full source sync and the script's disk/RAM checks.
If the codec will not build and you just want an image: `SHIELD_CODEC2=0 ./build-shield-a16.sh`.
If `repo sync` complains about local changes on a rerun:
`SHIELD_CODEC2=0 codec2/apply-codec2.sh ~/android/lineage-23.2`, then run the build again.

## Where it is likely to fail
1. **Compile:** the sources were written for Android 17. Module names they depend on were checked against
   Android 16; APIs and Soong syntax were not.
2. **Service crashes at start (SIGSYS):** the Android 16 seccomp policy may lack a system call. Add it to
   `external/ffmpeg_codec2/android.hardware.media.c2-ffmpeg-extended-seccomp_policy`.
3. **Picture wrong, or 10-bit fails:** the stock allocator is not the one this was tested with. Rebuild with
   `SHIELD_GRALLOC=gbm_mesa`. That changes graphics for the whole system, so keep a working image first.
4. **4K slow:** their kernel scales the NVDEC clock; ours (6.12) does not.

## Check on the device
    adb shell dumpsys media.player | grep c2.ffmpeg           # codecs registered
    adb logcat | grep -iE 'ffmpeg|envideo|HWACCEL|SIGSYS|avc:'  # while playing a video
    adb shell cat /sys/bus/platform/devices/54480000.nvdec/power/runtime_status   # "active" while decoding
Play the clips in `tests/` in a player with hardware decoding on. SELinux is permissive on these builds,
so `avc:` lines are warnings, not blocks.

## Not included
HDR display output (HDR.md); their VP9 profile 2 framework patch; NVDEC clock scaling; DRM playback.
The FFmpeg service also registers audio decoders and ranks above Android's own.

## Sharing source with the Waydroid tree
`SHIELD_REFERENCE=<waydroid tree>` borrows git history only (checked-out files and build output are not
shared). Keep the Waydroid tree in place afterwards. Tested on a toy repo, not on the real trees.
