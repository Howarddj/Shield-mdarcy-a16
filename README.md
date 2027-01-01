# Shield-mdarcy-a16

Master hub for running LineageOS 23.2 (Android 16, Android TV) on the NVIDIA Shield TV Pro 2019 (`mdarcy`),
with hardware video decode, HDR, and Dolby Vision picture adjustments rendered to HDR10.

True Dolby Vision output and AI upscaling are **not** goals: stock firmware provides them only with a locked bootloader.

| File | Contents |
|---|---|
| [ROADMAP.md](ROADMAP.md) | Tasks and status |
| [REPOS.md](REPOS.md) | Project repos, forks and upstream sources |
| [FINDINGS.md](FINDINGS.md) | What has been checked, with sources |
| [LOG.md](LOG.md) | Dated development log |
| [DECODER.md](DECODER.md) | Decoder review and porting plan |
| [HDR.md](HDR.md) | HDR output findings |
| [FIRST-BOOT.md](FIRST-BOOT.md) | Flashing and first tests |
| [CODEC2.md](CODEC2.md) | Hardware video codec: build and debug |
| `build-shield-a16.sh` | Builds the unmodified tree; needs about 64 GB RAM+swap and 350 GB disk. Syntax-checked only |
| `save-build.sh` | Copy the flashable files out of the build tree |

## Branches
| Branch | Build |
|---|---|
| `main` | Standard, no root |
| `ksu` | Rooted: KernelSU in the kernel and the TV manager app (see KERNELSU.md there) |

`git switch ksu` or `git switch main`, then run the build script. Both use the same build tree; after a
switch the script saves the last finished build and clears the old images.
