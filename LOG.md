# Development log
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
