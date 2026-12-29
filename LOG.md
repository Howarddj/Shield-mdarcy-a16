# Development log
## 2026-12-29
- shield-a16-nvdec c870d6e: added the two upstream power-domain fixes. Applied to Lineage's kernel; driver object and a Tegra210 device tree compiled; not run on hardware.
- Shield-mdarcy-a16: created roadmap, repo index, findings, this log, and added the build script (syntax-checked only).
- Forked the kernel, decoder driver and tegra-common repos.
- android_kernel_nvidia_kernel 72eac19 (branch shield-nvdec): committed both power-domain fixes. pmc.o and a Tegra210 device tree compiled; not run on hardware.
- vaapi-tegra-driver ffd0133 (branch shield): added missing include; native x86 build succeeds; not run.
- Reviewed decoder sources and wrote DECODER.md: port averne FFmpeg nvtegra backend to TegraDRM.
