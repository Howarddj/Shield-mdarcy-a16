# Decoder review (2026-12-29)
Reviewed: cyndis/vaapi-tegra-driver 49a56d3, averne/FFmpeg `nvtegra` caeec83.

## vaapi-tegra-driver
- Builds natively on x86 with one missing include added (branch `shield`). Not built for arm64, not run.
- Its bundled tegra_drm.h has no non-comment differences from Lineage's 6.12 header.
- MPEG2 and experimental H.264; 8-bit NV12 surfaces only; each frame waits synchronously.
- Still carries the old DRM_IOCTL_TEGRA_SUBMIT path.
- A VA-API driver is no use to Android apps directly. MIT-style licence (NVIDIA copyright).

## averne FFmpeg
- Has H.264 and HEVC including 10-bit (P010), GPL-2.0-or-later.
- Kernel access is concentrated in libavutil/nvtegra.c (about 1,000 lines), written for nvhost/nvmap.

## Plan
Replace the nvhost/nvmap backend in nvtegra.c with TegraDRM calls, using vaapi-tegra-driver as the
reference, and keep averne's codec code. Then expose FFmpeg to Android through a Codec2 component.
This replaces the earlier idea of adding HEVC to the VA-API driver.

| nvtegra.c needs | TegraDRM equivalent |
|---|---|
| channel open/close | channel open/close ioctls |
| nvmap allocate/map | GEM create/mmap and channel map |
| nvmap from existing memory | to be checked (dma-buf import is the likely route) |
| cmdbuf, relocs, syncpoint increments | channel submit with buffer table |
| syncpoint wait | syncpoint wait ioctl |
| get/set NVDEC clock rate | none in the UAPI: 4K performance risk |

## Port status (2026-12-29)
Done: see shield-a16-nvdec/ffmpeg-tegradrm. Differences from the plan table: user memory is bounced
through GEM buffers (no import in TegraDRM); clock control is a no-op.

Update: the image now uses ThaMichie/envideo instead of this port (CODEC2.md).
