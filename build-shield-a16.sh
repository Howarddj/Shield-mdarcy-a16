#!/usr/bin/env bash
# LineageOS 23.2 (Android 16) Android TV build for Shield TV Pro 2019 (mdarcy), via the "foster" tree.
# Experimental: there are no official 23.2 builds for this device and this script has not been run end to end.
# Dolby Vision and AI upscaling do NOT work on these images (both need a locked bootloader).
# Usage: ./build-shield-a16.sh [source-dir]     (builds only, never flashes)

die() { echo "ERROR: $*" >&2; exit 1; }
TOP="${1:-$HOME/android/lineage-23.2}"

# --- preflight ---
missing=()
for c in repo git git-lfs brotli 7z simg2img tar ar zstd wget identify convert unlz4 \
         patchelf llvm-objdump eu-unstrip rsync bc cpio zip unzip ccache; do
    command -v "$c" >/dev/null 2>&1 || missing+=("$c")
done
if [ "${#missing[@]}" -gt 0 ]; then
    echo "Missing commands: ${missing[*]}"
    die "install with: sudo pacman -S --needed base-devel repo git git-lfs brotli 7zip android-tools zstd wget imagemagick lz4 patchelf llvm elfutils rsync bc cpio zip unzip ccache"
fi
git config --global user.name >/dev/null && git config --global user.email >/dev/null \
    || die "set git config --global user.name and user.email first"

mkdir -p "$TOP" || die "cannot create $TOP"
mem_gb=$(awk '/^(MemTotal|SwapTotal):/ {t+=$2} END {print int(t/1048576)}' /proc/meminfo)
disk_gb=$(df -BG --output=avail "$TOP" | tail -1 | tr -dc '0-9')
[ "$mem_gb" -ge 60 ] || die "RAM + swap is ${mem_gb} GB; LineageOS wants 64 GB. Add a swapfile."
if [ ! -d "$TOP/.repo" ]; then
    [ "$disk_gb" -ge 350 ] || die "only ${disk_gb} GB free in $TOP; allow at least 350 GB"
fi

# --- source ---
cd "$TOP" || die "cannot enter $TOP"
[ -d .repo ] || repo init -u https://github.com/LineageOS/android.git -b lineage-23.2 --git-lfs --no-clone-bundle \
    || die "repo init failed"
repo sync -c -j4 --no-clone-bundle --no-tags || die "repo sync failed (rerun to resume)"

# --- device trees, kernel, vendor files ---
# shellcheck disable=SC1091
source build/envsetup.sh
breakfast foster || die "breakfast failed (device dependencies)"
# --- kernel fixes (NVDEC power domain) ---
# Applied on top of whatever Lineage kernel was synced; safe to rerun.
kdir="$TOP/kernel/platform/kernel-6.12/vendor/nvidia/kernel"
fork=https://github.com/Howarddj/android_kernel_nvidia_kernel
[ -e "$kdir/.git" ] || die "kernel source not found in $kdir"
git -C "$kdir" fetch -q "$fork" shield-nvdec || die "cannot fetch the patched kernel branch"
for c in 77c7a33 72eac19; do
    if git -C "$kdir" format-patch -1 --stdout "$c" | git -C "$kdir" apply --reverse --check >/dev/null 2>&1; then
        echo "Kernel fix $c already present"
    else
        git -C "$kdir" cherry-pick "$c" || {
            git -C "$kdir" cherry-pick --abort
            die "kernel fix $c no longer applies to Lineage's kernel"
        }
    fi
done

# Downloads NVIDIA's own firmware packages listed in the trees and extracts the needed files.
./device/nvidia/foster/extract-files.sh || die "vendor file extraction failed"

# --- build ---
export USE_CCACHE=1 CCACHE_EXEC=/usr/bin/ccache
ccache -M 50G >/dev/null
brunch foster || die "build failed"

out="$TOP/out/target/product/foster"
echo
echo "Built. Files for the Shield Pro 2019:"
ls -lh "$out"/lineage-23.2-*.zip "$out"/boot.img "$out"/recovery.img "$out"/install/mdarcy.dtb.img
