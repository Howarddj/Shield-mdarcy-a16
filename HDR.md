# HDR output on Tegra210 (2026-12-29)
## Finding
Tegra210 display windows have no 10-bit formats (NVIDIA downstream dc_config.h: T210 = T124 list).
NVIDIA's 4K HDR10 path is a "YUV420 bypass": 10-bit 4:2:0 is pre-packed into an 8-bit BGRA frame,
horizontal timings and pixel clock are scaled by 8/5, and the HDMI general control packet declares
30 bits per pixel. Source: arter97/android_kernel_nvidia_shieldtablet, drivers/video/tegra/dc
(dc.c `yuv_420_10b_path`, hdmi2.0.c `FB_VMODE_Y420 | FB_VMODE_Y30`). That tree is older than the
Shield 2019's; the B01 chip was not separately checked.

## Done
Kernel branch `shield-hdr` (4f8b8def3): HDR_OUTPUT_METADATA and BT.2020 Colorspace on HDMI. Compile-tested
only, not in the build script. Signalling only: pixels stay 8-bit, so expect possible banding.
BT.2020 also needs the composer to supply correctly converted pixels.

## Not done
- 10-bit bypass: needs a packer (VIC or GPU shader), the packing layout, mode scaling and deep colour.
- Composer support for these properties in drm_hwcomposer: not checked.

## Composer check (LineageOS android_external_drm_hwcomposer-upstream 101076f)
It handles HDR_OUTPUT_METADATA and Colorspace, but enables HDR only if, among other things, the
primary plane has a DRM colour pipeline (and `vendor.hwc.drm.enable_color_pipeline` is set) and the
CRTC has a gamma LUT. Lineage's 6.12 drm/tegra has neither. So the kernel patch alone will not give
Android HDR output; HDR video should be expected to display as SDR. Routes: add those features to
drm/tegra, or patch the composer. Neither is started.
