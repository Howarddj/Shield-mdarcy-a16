# Roadmap
| # | Task | Status |
|---|---|---|
| 1 | NVDEC power domain under NVJPG (kernel) | Patched and part-compiled; untested on hardware |
| 2 | Build the current tree and boot it on the Shield | Not started (needs the owner's PC and Shield) |
| 3 | Confirm tegra-drm registers NVDEC and it powers up | Not started |
| 4 | Port FFmpeg nvtegra backend to the TegraDRM uAPI (see DECODER.md) | Ported; passes fake-device test; never run on hardware |
| 5 | HEVC Main/Main10 decode | Not started |
| 6 | Codec2 service for Android apps | Not started |
| 7 | HDR output: signalling patched (shield-hdr, compile only); 10-bit needs YUV420 bypass (HDR.md) | Part done |
| 8 | Player using libplacebo for Dolby Vision reshaping, HDR10 output | Not started |

Item 7 may also need changes in the display composer (drm_hwcomposer); not yet checked.
