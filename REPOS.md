# Project repos
| Repo | Purpose |
|---|---|
| [Howarddj/Shield-mdarcy-a16](https://github.com/Howarddj/Shield-mdarcy-a16) | Master tracking hub |
| [Howarddj/shield-a16-nvdec](https://github.com/Howarddj/shield-a16-nvdec) | Kernel patches and decoder work |
| [Howarddj/shield-a16-upscaler](https://github.com/Howarddj/shield-a16-upscaler) | Open AI video upscaler (prototype) |
| [Howarddj/shield-mdarcy-aosp](https://github.com/Howarddj/shield-mdarcy-aosp) | Plain-AOSP build; `main` unrooted, `ksu` rooted |

# Forks
| Fork | Branch | State |
|---|---|---|
| [Howarddj/android_kernel_nvidia_kernel](https://github.com/Howarddj/android_kernel_nvidia_kernel) | shield-nvdec, shield-hdr | Not needed to build: NVDEC fixes are in patches/; HDR patch is in shield-a16-nvdec |
| [Howarddj/KernelSU](https://github.com/Howarddj/KernelSU) | tv | KernelSU manager for TV, boot-loop safe mode, build-manager.sh |
| [Howarddj/vaapi-tegra-driver](https://github.com/Howarddj/vaapi-tegra-driver) | shield | Build fix, ffd0133 |
| [Howarddj/android_device_nvidia_tegra-common](https://github.com/Howarddj/android_device_nvidia_tegra-common) | lineage-23.2 | Unchanged (38177fe) |

# Upstream sources used (branch lineage-23.2 unless noted)
- LineageOS/android_device_nvidia_foster, t210-common, tegra-common, shield-common
- LineageOS/android_device_mainline_common
- LineageOS/android_kernel_nvidia_tegra-build, android_hardware_nvidia_t21x_lineage

# Third-party video stack (pinned, not forked)
ThaMichie/Envideo, ThaMichie/android_external_ffmpeg, ThaMichie/android_external_ffmpeg_codec2 (see CODEC2.md).
If any disappears the build breaks; forking all three would protect against that.

The build uses no forks of ours. Changes to Lineage source live in `patches/<project path>/`.
