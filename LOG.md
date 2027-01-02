# Development log
## 2027-01-01 - shield-mdarcy-aosp split into standard and KernelSU branches
- shield-mdarcy-aosp `main` ded8b5c is the unrooted build; `ksu` b4ada24 adds KernelSU in the kernel
  and the TV manager (KernelSU fork 66ebde1) in the ROM; `build.sh` builds the manager if missing.
- Tested: patches apply and switch between branches on test checkouts; shell syntax.
  Untested: neither branch built since this change, and nothing booted.

## 2027-01-01 - KernelSU TV manager, safe-mode guard, Arch builds
- Howarddj/KernelSU branch `tv` (9546067, from v3.3.2): TV launcher entry and banner, D-pad focus
  outline, navigation rail on TV, boot-loop safe mode in ksud, `build-manager.sh`.
- Shield-mdarcy-a16 and shield-mdarcy-aosp: kernel patch 0004 (trust the manager named in
  `manager.mk`) and the build-script step that copies it in.
- Tested: `build-manager.sh` in an Arch container (APK v2-signed, leanback entry present);
  shield-mdarcy-aosp `tools/build-kernel.sh` (Kleaf) in an Arch container with that key, success.
  Boot-guard counting logic on the host.
- Untested: anything on a Shield; the TV interface (no emulator); `build-shield-a16.sh` with these
  changes (syntax check only); a full Android build.
- The built Image.gz contains the manager key hash and not the official one.
- Note: the kernel BTF step ran out of memory on an 8 GB machine while Gradle was also building.

## 2026-12-29
- shield-a16-nvdec c870d6e: added the two upstream power-domain fixes. Applied to Lineage's kernel; driver object and a Tegra210 device tree compiled; not run on hardware.
- Shield-mdarcy-a16: created roadmap, repo index, findings, this log, and added the build script (syntax-checked only).
- Forked the kernel, decoder driver and tegra-common repos.
- android_kernel_nvidia_kernel 72eac19 (branch shield-nvdec): committed both power-domain fixes. pmc.o and a Tegra210 device tree compiled; not run on hardware.
- vaapi-tegra-driver ffd0133 (branch shield): added missing include; native x86 build succeeds; not run.
- Reviewed decoder sources and wrote DECODER.md: port averne FFmpeg nvtegra backend to TegraDRM.
- 2026-12-29, shield-a16-nvdec 9455426: ported FFmpeg nvtegra to TegraDRM. ARM64 cross-build OK; x86 ASan run against a fake device OK (HEVC 8/10-bit, H.264, download). Untested on hardware; output pictures unverified.
- Owner is getting a Shield for development (Shield TV Pro 2019, mdarcy).
- 2026-12-29, this repo: build-shield-a16.sh now cherry-picks kernel fixes 77c7a33 and 72eac19 from the shield-nvdec branch after breakfast. Step tested twice on a kernel checkout; full script still never run.
- 2026-12-29, android_kernel_nvidia_kernel 4f8b8def3 (shield-hdr): HDR metadata and BT.2020 signalling. Compile-tested only.
- 2026-12-29, shield-a16-nvdec: cross-check of TegraDRM port against original nvhost code matched (8 cases, fake devices); HDR patch added to patches/.
- 2026-12-29, this repo: FIRST-BOOT.md and tests/ (on-device NVDEC check). Script dry-run with a stand-in adb only.
- 2026-12-29, shield-a16-upscaler 2255346: new repo. Two small 2x luma networks, GLES 3.1 compute shaders, mpv shader, arm64 benchmark. Shaders match the models on Mesa llvmpipe (under 1 level in 255); arm64 build compiles. PSNR gain over bicubic on two photos is 0.1-0.5 dB. Never run on a Shield; speed unknown.
- 2026-12-29, this repo: codec2/ integration, CODEC2.md, build script options. Tested: script syntax, XML parse, apply-codec2.sh on real 23.2 device trees (both allocator modes, reruns, removal), pinned commits fetch. Untested: any Android compile, the build script end to end, hardware.
- 2026-12-29, shield-a16-upscaler bc1d738: retrained on 245 Tears of Steel and Sintel frames (CC BY 3.0). On held-out Big Buck Bunny frames: bicubic 41.26 dB, fast 42.14, quality 42.25 (clean); 38.56 / 38.82 / 38.95 (JPEG 80). Shaders match models on llvmpipe. Still never run on a Shield.
- 2026-12-29, this repo: build script SHIELD_REFERENCE, Mesa tool check, mesa-tools join. Tested: syntax, reference checks, repo --reference on a toy manifest. Not run on real trees.
- 2026-12-29, this repo: kernel NVDEC fixes moved to patches/; script applies them to Lineage source (git am -3). Tested: apply and rerun on current lineage-23.2_6.12, result identical to the fork branch. Not compiled in an Android build.
- 2026-12-29, shield-a16-upscaler f34f0be: added H.264/HEVC clip training, evaluate.py and a brightness level test. Retrained; codec models were within 0.07 dB better on compressed clips and up to 0.33 dB worse on clean, so shipped weights are unchanged (bc1d738). Gain over bicubic on compressed clips is 0 to 0.4 dB. PC only; never run on a Shield.
- 2026-12-29, shield-a16-upscaler 3e3d4af: added FSR1 comparison and trial models (deep, large). large (about 5x quality's arithmetic) gained about 0.1 dB on compressed clips. FSR1 scored lower in PSNR but looked clearly crisper in a few enlarged crops. Shipped weights unchanged. PC only.
- 2026-12-29, shield-a16-upscaler d24ba69: added sharp model (perceptual loss, sharpened targets). Visibly crisper than quality in a few crops; FSR1 still scores better on LPIPS in 4 of 6 cases. FSR1 is the fallback for the ROM. Shaders match on llvmpipe; never run on a Shield.
- 2026-12-30, shield-a16-upscaler fa9ddfe: low/medium/high detail levels (GAN fine-tune, mixed weights), demo split, any output size. high beats FSR1 on LPIPS on Tears of Steel, loses on Big Buck Bunny; steadier frame to frame than FSR1. Shaders match on llvmpipe, arm64 build compiles. Not watched in motion; never run on a Shield.
- 2026-12-30, this repo: added SHIELD_SHALLOW=1 (repo init --depth=1). Tested: syncing the kernel project and the pinned video repos gives 1 commit each, patches apply and rerun skips. Full Lineage sync, space saved and Android build untested.
- 2026-12-30, shield-a16-upscaler 669fe4a: retrained the High detail level with 141 CC BY camera clips added. On unseen camera clips (125 frames) +0.08 to +0.55 dB and LPIPS 0.002-0.003 better than the previous High; no real change on the two films; hard to see in crops. A 200k-step quality retrain was softer on LPIPS and not shipped. Shader tests pass on llvmpipe. PC only; never run on a Shield.
- 2026-12-31, this repo: build script asks for the build folder (default beside the clone) and remembers it; ccache in <tree>/.ccache; logs in logs/. Tested: the folder choice on its own (default, remembered, new argument, rejected paths). Full script still never run through.
- 2026-12-31, this repo: first local build (owner) reached 36% and failed: external/ffmpeg passes a warning flag Android 16 clang rejects. Fixed with patches/external/ffmpeg. Tested: patch applies and rerun skips; not yet rebuilt.
- 2026-12-31, this repo (727aff5): owner ran SHIELD_ONLY=codec2 locally, com.android.hardware.media.c2.ffmpeg built (6562/6562, 58 min). Full image not yet built; nothing run on hardware.
- 2026-12-31/2027-01-01, this repo: owner's full build compiled the kernel, then failed copying max77620-restart.ko and panel-jdi-58-1440-810.ko. Removed both from device/nvidia/foster modules.mk (patches/device/nvidia/foster). Tested: patch applies to aa1bf70. Not rebuilt; reboot on hardware untested.
- 2027-01-01, this repo: build script skips NVIDIA vendor extraction when the trees' extract lists and scripts are unchanged. Tested with a stub extractor (first run, skip, change, forced failure); not in a real build.
- 2027-01-01, this repo: second full build failed the same way on rm31080a_ctrl.ko/rm31080a_ts.ko (Raydium touchscreen); removed with patch 0002. Checked every module in foster modules.mk against the kernel sources: none left without a source. Not rebuilt.
- 2027-01-01, this repo and shield-mdarcy-aosp: KernelSU v3.3.2 built into the kernel (patches/.../vendor/nvidia/kernel/0003, KERNELSU.md). Tested: applies with git am and rerun is detected; arm64 gki_defconfig Image at kernel 23386fcd builds and links with CONFIG_KSU=y (Ubuntu clang 18, BTF and debug info off). Not built with Kleaf or a full Android build; manager and root not tried on hardware.
- 2027-01-01, this repo: third full build failed sepolicy_test: device/nvidia/sepolicy labels /system/lib/modules system_dlkm_file. Removed the label (patches/device/nvidia/sepolicy); build now uses m -k bacon. Tested: patch applies, syntax. Not rebuilt.
- 2027-01-01, this repo: fourth full build reached system.img; failed on recovery.img 188616 bytes over and thermal HAL version. Added patches/hardware/linaro/libpm (IThermal V1 -> V3, new methods return unsupported) and patches/vendor/lineage (drop nano from recovery; measured to save 263052 bytes of compressed ramdisk). Tested: patches apply. Not rebuilt.
- 2027-01-01, shield-a16-upscaler 9c030f3: studied Real-ESRGAN, Anime4K, waifu2x, ArtCNN, ECBSR, ncnn ports. New High level (U-Net discriminator, weight averaging): 0.2-0.4 dB and slightly better LPIPS on clean clips, level on compressed. ECBSR blocks, dense CReLU layout and a 2x larger model gave no real gain. High is still behind Anime4K GAN S on the two films (LPIPS). Shader tests pass on llvmpipe. PC only; not watched in motion; never run on a Shield.
- 2027-01-01, this repo: fifth full build failed making the OTA zip: non_ab_ota.py zips the target-files directory without -y, so RECOVERY/RAMDISK/d was followed into the host /sys/kernel/debug. Added patches/build/make. recovery.img (26693632) and vintf checks passed in that run. Tested: zip -y keeps the link, on a small tree. Not rebuilt.
- 2027-01-01, shield-a16-upscaler 1ee5ee7: added pc/run.sh (GPU training of five High variants and comparison), device support in train.py/gan.py, fetch_stock.py now reads only the needed part of each file. Tested end to end on CPU with 2 steps per stage; not run on a GPU.
- 2027-01-01, this repo: KernelSU is now opt-in (SHIELD_KSU=1); its patches moved to patches-ksu/. Without it the script also resets the kernel project if KernelSU is still there. Tested: on then off on a kernel tree at 23386fcd, with repo sync stood in for by a git checkout. Not tried in a real build. The 11:18 and 13:03 builds on 2027-01-01 included KernelSU.
- 2027-01-01, this repo: KernelSU is on by default again; SHIELD_KSU=0 leaves it out. Tested: syntax check only for this change. The 16:24 build log shows the KernelSU patches applied, with no manager.mk.
- 2027-01-01, this repo and KernelSU (tv): the ROM now carries the TV manager and installs it after boot; build-manager.sh copies the APK to ~/.config/shield-ksu/. Tested: script block and install.sh with stand-in files and a stub pm; foster patch applies. Not built, not run on a Shield (the init job and its SELinux context in particular).
- 2027-01-01, this repo: first successful full build (owner's PC, 16:24 run, 1h28m): lineage-23.2-20270101-UNOFFICIAL-foster.zip (846 MB), boot.img, recovery.img, mdarcy.dtb.img. Includes KernelSU in the kernel, trusting only the official manager; no manager app in the ROM. Nothing flashed or run on a Shield.
- 2027-01-01, this repo: added save-build.sh (copies zip, boot, recovery and DTB with checksums). Tested on a stand-in tree, not on the real one.
- 2027-01-01, this repo: split into main (standard, no KernelSU) and ksu (rooted). SHIELD_KSU removed. Script runs installclean when the build type changes, after saving the last build. Tested: syntax, and the switch logic with stand-ins; neither branch built since the split.
- 2027-01-02, shield-a16-upscaler (code at 1ee5ee7, no new commit there): ran pc/run.sh on the laptop's RTX 4060 (finished 03:10). Four High variants (50k steps) and a 2x model, scored against shipped High on footage kept out of training. None shipped. LPIPS on H.264 CRF 23, camera / Big Buck Bunny / Tears of Steel: shipped 0.071/0.160/0.155; control 0.075/0.166/0.153; less-pixel 0.078/0.169/0.153; more-gan 0.076/0.169/0.152; sharper 0.081/0.182/0.151; big 0.075/0.166/0.148; Anime4K GAN S 0.069/0.144/0.150. Untested: viewing in motion or on a TV, Shield.
- 2027-01-02, shield-a16-upscaler 40a78c1: repeated the High detail run and scored stages 500-5000 steps on 9 held-out tests. Mean LPIPS / PSNR: shipped 0.1113/38.62, 2000 0.1113/38.86, 3000 0.1100/38.70, 5000 rerun 0.1120/38.58. Gain at 3000 is within rerun spread, so weights unchanged. Decision: pause quality tuning; next is speed on a Shield. PC only.
