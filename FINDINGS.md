# Findings (checked 2026-12-29)
## Device and tree
- `mdarcy` builds through the unified `foster` target. https://wiki.lineageos.org/devices/mdarcy/
- Official foster downloads are still lineage-22.2 (Android 15). https://download.lineageos.org/foster
- Dolby Vision and AI upscaling need a locked bootloader. https://xdaforums.com/t/rom-official-lineageos-for-the-shield-android-tv.3632652/page-44

## Android 16 tree as it stands
- 6.12 kernel, mesa/nouveau graphics, drm_hwcomposer.
- No hardware video decoder is enabled for Android.
- The 22.2 tree uses the 4.9 kernel with NVIDIA's nvgpu driver.

## Kernel (android_kernel_nvidia_kernel, lineage-23.2_6.12, 23386fc)
- NVDEC enabled for Tegra210 by commit 948c14c; the driver uses the TegraDRM uAPI, not V4L2.
- Lacked the NVDEC-under-NVJPG power fix (upstream c6935858 and 4521950c). https://notcve.org/cve/CVE-2026-157421
- drm/tegra has no HDR metadata property and no 10-bit plane formats.

## Userspace
- cyndis/vaapi-tegra-driver: MPEG2, very experimental H.264, no HEVC; last commit 2021.
- averne's FFmpeg nvtegra series has HEVC, but for NVIDIA's nvmap/nvhost interfaces.
- antevens/tegra-va-driver is for Jetson Orin, so not directly usable.
- No Android userspace for TegraDRM NVDEC found on Lineage's Gerrit (commit-message search).
- Lineage 6.12 drm/tegra: NVDEC, VIC and NVJPG define no address-register check (is_addr_reg).
- TegraDRM uAPI has no engine clock control and no user-memory import.
- Tegra210 display windows are 8-bit only; NVIDIA uses a YUV420 10-bit bypass (HDR.md).
- drm_hwcomposer HDR needs a plane colour pipeline and CRTC gamma LUT, which drm/tegra lacks (HDR.md).
- 2026-12-29: ThaMichie/local_manifests shows NVDEC decode via Codec2 + envideo (TegraDRM) on Pixel C, Android 17. LineageOS 24.0 Tegra enables the FFmpeg Codec2 HAL (software only upstream). Earlier "no hardware decoder" statement is out of date.
- Upscaler: on H.264/HEVC test clips the small networks gain only 0 to 0.4 dB PSNR over bicubic, whether trained on JPEG or codec damage (shield-a16-upscaler README, checked 2026-12-29).
- Upscaler: a larger network is not the fix (about +0.1 dB at 5x the cost); FSR1 looks sharper than our models despite lower PSNR (checked 2026-12-29, a few crops, PC screen).
- Upscaler: perceptual training improved sharpness but did not clearly beat FSR1 (checked 2026-12-29, PC only).
- Upscaler: with GAN detail training the high level beats FSR1 on live-action test clips (LPIPS), not on animation (checked 2026-12-30, PC only).
- Upscaler: adding 141 camera clips gained little (about 0.1 to 0.5 dB, LPIPS 0.002-0.003 on unseen camera clips), so more footage alone is unlikely to give a visible step (checked 2026-12-30, PC only).

## Foster tree lists modules the kernel lacks (2027-01-01)
modules.mk lists max77620-restart and panel-jdi-58-1440-810; no driver for either is in Lineage lineage-23.2_6.12 or lineage-24.0_6.18, lineage-oot or tegra-build. Also rm31080a_ctrl and rm31080a_ts (Raydium touchscreen). Removed by patch. The TV has no built-in panel or touchscreen. Assumption, untested: restart is handled by PSCI firmware, so reboot and reboot-to-recovery need checking on the Shield.

## Recovery partition size (2027-01-01)
foster recovery.img limit is 26767360 bytes; the 23.2 build came to 26955776. Ramdisk is already XZ. nano_recovery removed; margin about 74 KB. If it overflows again, SATA and MTD modules in recovery are worth about 245 KB.
- Upscaler: Anime4K GAN S beats our High on LPIPS on the two test films and about ties on camera H.264, at about twice the arithmetic; the cause is not size alone or block design, so training recipe is the next thing to test (checked 2027-01-01, PC only).
- Upscaler: training the High detail stage 10x longer (50k steps) made it worse than the shipped 5k on LPIPS and PSNR in almost every test; less pixel loss, sharper targets and more GAN weight did not clearly help; a 2x model beat shipped High on LPIPS only on Tears of Steel. Shorter detail runs are an untried idea (2027-01-02, RTX 4060, PC only).
- Upscaler: shorter High detail training (2000-3000 steps) is about level with 5000 within rerun noise; quality tuning paused, Shield speed is the open question (2027-01-02).
