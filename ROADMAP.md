# Roadmap
| # | Task | Status |
|---|---|---|
| 1 | NVDEC power domain under NVJPG (kernel) | Patched and part-compiled; untested on hardware |
| 2 | Build the current tree and boot it on the Shield | Full build succeeded 2027-01-01; not yet flashed or booted (needs a Shield) |
| 3 | Confirm tegra-drm registers NVDEC and it powers up | Not started |
| 4 | Port FFmpeg nvtegra backend to the TegraDRM uAPI (see DECODER.md) | Done but superseded by envideo (CODEC2.md) |
| 5 | HEVC Main/Main10 decode | Not started |
| 6 | Codec2 service for Android apps | Package compiles on 23.2 (2026-12-31); full image and hardware untested |
| 7 | HDR output: signalling patched (shield-hdr, compile only); 10-bit needs YUV420 bypass (HDR.md) | Part done |
| 8 | Player using libplacebo for Dolby Vision reshaping, HDR10 output | Not started |
| 9 | Open upscaler (shield-a16-upscaler): benchmark on Shield, hook video layers in SurfaceFlinger with detail levels and demo mode | Levels and demo done in shaders; not in the ROM |

Item 7 may also need changes in the display composer (drm_hwcomposer); not yet checked.

## KernelSU
On by default (`SHIELD_KSU=0` leaves it out), with a TV manager fork; see KERNELSU.md. [compiled, untested on hardware]
