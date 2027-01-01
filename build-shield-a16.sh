#!/usr/bin/env bash
# LineageOS 23.2 (Android 16) Android TV build for Shield TV Pro 2019 (mdarcy), via the "foster" tree.
# Experimental: there are no official 23.2 builds for this device and this script has not been run end to end.
# Dolby Vision and AI upscaling do NOT work on these images (both need a locked bootloader).
# Usage: ./build-shield-a16.sh [source-dir]     (builds only, never flashes; run from a clone of the repo)
# The first run asks where to build and remembers it (state/tree). Give a source-dir to change it.
# Source, output and compiler cache all go in that folder; logs go in logs/ next to this script.
#   SHIELD_ONLY=codec2       build just the video codec package, to find errors quickly
#   SHIELD_SHALLOW=1         download source without history (less space). Set it on the first run.
#   SHIELD_EXTRACT=1         download and extract NVIDIA's files again
#   SHIELD_CODEC2=0          build without the hardware video codec
#   SHIELD_GRALLOC=gbm_mesa  use the graphics allocator the codec was tested with (see CODEC2.md)
#   SHIELD_REFERENCE=DIR     borrow git history from an existing Android tree (e.g. your Waydroid one) instead
#                            of downloading it again. DIR must then stay where it is, or this tree breaks.

die() { echo "ERROR: $*" >&2; exit 1; }
here="$(cd "$(dirname "$0")" && pwd)"
[ -f "$here/codec2/apply-codec2.sh" ] || die "codec2/ not found next to this script; clone the whole repo"

# --- where to build ---
free_gb() { local p="$1"; while [ ! -d "$p" ]; do p="$(dirname "$p")"; done; df -BG --output=avail "$p" | tail -1 | tr -dc '0-9'; }
TOP="${1:-}"
[ -n "$TOP" ] || TOP="$(cat "$here/state/tree" 2>/dev/null)"
if [ -z "$TOP" ]; then
    def="$(dirname "$here")/lineage-23.2"
    TOP="$def"
    if [ -t 0 ]; then
        echo "Where should the build go? Default: $def ($(free_gb "$def") GB free)"
        read -r -p "Folder [Enter for the default]: " TOP
        TOP="${TOP:-$def}"
    fi
fi
TOP="$(realpath -m "${TOP/#\~/$HOME}")"
case "$TOP/" in "$here/"*) die "the build folder can't be inside the project folder ($here)" ;; esac
[[ "$TOP" != *[[:space:]]* ]] || die "the build folder path can't contain spaces: $TOP"
mkdir -p "$here/state" "$here/logs" && printf '%s\n' "$TOP" > "$here/state/tree" || die "cannot write in $here"
log="$here/logs/build-$(date +%Y%m%d-%H%M%S).log"
exec > >(tee "$log") 2>&1
echo "Building in $TOP (log: $log)"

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

python3 -I -c 'import mako, yaml' 2>/dev/null && command -v meson >/dev/null && command -v glslangValidator >/dev/null \
    || die "Mesa build tools missing: sudo pacman -S --needed meson glslang python-mako python-yaml"

ref="${SHIELD_REFERENCE:-}"
min_disk=350
shallow="${SHIELD_SHALLOW:-0}"
if [ "$shallow" = 1 ]; then
    [ -z "$ref" ] || die "use SHIELD_SHALLOW or SHIELD_REFERENCE, not both"
    min_disk=250      # estimate, not measured
fi
if [ -n "$ref" ]; then
    ref="$(realpath -e "$ref")" || die "SHIELD_REFERENCE does not exist"
    [ -d "$ref/.repo/project-objects" ] || die "$ref is not an Android source tree (no .repo/project-objects)"
    [ ! -f "$ref/.repo/project-objects/LineageOS/android_build_make.git/shallow" ] \
        || die "$ref is a shallow checkout; it cannot be borrowed from"
    min_disk=250      # estimate: files and build output are not shared
fi
min_disk="${MIN_FREE_GB:-$min_disk}"

mkdir -p "$TOP" || die "cannot create $TOP"
mem_gb=$(awk '/^(MemTotal|SwapTotal):/ {t+=$2} END {print int(t/1048576)}' /proc/meminfo)
disk_gb=$(df -BG --output=avail "$TOP" | tail -1 | tr -dc '0-9')
[ "$mem_gb" -ge 60 ] || die "RAM + swap is ${mem_gb} GB; LineageOS wants 64 GB. Add a swapfile."
if [ ! -d "$TOP/.repo" ]; then
    [ "$disk_gb" -ge "$min_disk" ] || die "only ${disk_gb} GB free in $TOP; allow at least $min_disk GB (MIN_FREE_GB overrides)"
fi

# --- source ---
cd "$TOP" || die "cannot enter $TOP"
[ -d .repo ] || repo init -u https://github.com/LineageOS/android.git -b lineage-23.2 --git-lfs --no-clone-bundle ${ref:+--reference="$ref"} $([ "$shallow" = 1 ] && echo --depth=1) \
    || die "repo init failed"
if [ "$shallow" = 1 ] && [ "$(git --git-dir=.repo/manifests.git config repo.depth)" != 1 ]; then
    echo "WARNING: this tree was first set up with history, so SHIELD_SHALLOW saves nothing here"
fi
mkdir -p .repo/local_manifests && cp "$here/codec2/shield-codec2.xml" .repo/local_manifests/ || die "cannot add local manifest"
repo sync -c -j4 --no-clone-bundle --no-tags || die "repo sync failed (rerun to resume)"

if [ -n "$ref" ] && ! grep -qs . .repo/project-objects/LineageOS/android_build_make.git/objects/info/alternates; then
    echo "WARNING: this tree was not set up to borrow from $ref, so SHIELD_REFERENCE saves nothing here"
fi

# prebuilts/mesa-tools ships big libraries in pieces and joins them on first use, which fails on a
# read-only source tree during the build (seen on the Android 17 Waydroid build). Join them now.
for sum in prebuilts/mesa-tools/root/lib64/*.sha256; do
    [ -f "$sum" ] || continue
    lib="${sum%.sha256}"
    [ -f "$lib" ] && continue
    cat "$lib".part.* > "$lib.tmp" && [ "$(sha256sum "$lib.tmp" | cut -d' ' -f1)" = "$(cut -d' ' -f1 "$sum")" ] \
        && mv "$lib.tmp" "$lib" || die "could not assemble $lib"
done

# --- device trees, kernel, vendor files ---
# shellcheck disable=SC1091
source build/envsetup.sh
breakfast foster || die "breakfast failed (device dependencies)"
# --- source patches ---
# patches/<project path>/*.patch are applied to Lineage's own source, so no forks are needed.
# Safe to rerun; a repo sync drops them again and this puts them back.
[ -d "$here/patches" ] || die "patches/ not found next to this script; clone the whole repo"
# The ksu branch adds patches-ksu/ (KernelSU); this branch or a switch back to main decides what applies.
sets=("$here/patches")
kproj=kernel/platform/kernel-6.12/vendor/nvidia/kernel
if [ -d "$here/patches-ksu" ]; then
    sets+=("$here/patches-ksu")
elif [ -e "$TOP/$kproj/drivers/kernelsu/Kconfig" ]; then
    echo "KernelSU: removing it from the kernel tree"
    rm -f "$TOP/$kproj/drivers/kernelsu/manager.mk"
    (cd "$TOP" && repo sync -d -l "$kproj") || die "could not reset $kproj"
    [ ! -e "$TOP/$kproj/drivers/kernelsu/Kconfig" ] || die "KernelSU is still in $kproj"
fi
while IFS= read -r dir; do
    proj="${dir#"$here"/}"; proj="${proj#*/}"
    [ -e "$TOP/$proj/.git" ] || die "no project $proj in $TOP for the patches in $dir"
    for p in "$dir"/*.patch; do
        # applied if its commit is there, or if it reverses cleanly
        subj="$(git mailinfo /dev/null /dev/null < "$p" | sed -n 's/^Subject: //p')"
        if { [ -n "$subj" ] && git -C "$TOP/$proj" log --format=%s -n 300 | grep -Fxq -- "$subj"; } ||
            git -C "$TOP/$proj" apply --reverse --check "$p" >/dev/null 2>&1; then
            echo "already applied: $proj $(basename "$p")"; continue
        fi
        git -C "$TOP/$proj" am -q -3 "$p" || {
            git -C "$TOP/$proj" am --abort
            die "$(basename "$p") no longer applies to $proj"
        }
        echo "applied: $proj $(basename "$p")"
    done
done < <(for set in "${sets[@]}"; do find "$set" -type f -name '*.patch' -printf '%h\n' | LC_ALL=C sort -u; done)

# Trust the KernelSU manager you built yourself (made by build-manager.sh in your KernelSU fork).
mk="${KSU_MANAGER_MK:-$HOME/.config/shield-ksu/manager.mk}"
ksu="$TOP/kernel/platform/kernel-6.12/vendor/nvidia/kernel/drivers/kernelsu"
if [ "${SHIELD_KSU:-1}" != 1 ]; then
    echo "KernelSU: not included (SHIELD_KSU=0)"
elif [ -f "$mk" ]; then
    cp "$mk" "$ksu/manager.mk" || die "cannot copy $mk"
    echo "KernelSU: trusting your manager ($mk)"
else
    rm -f "$ksu/manager.mk"
    echo "KernelSU: no $mk, only the official manager will be trusted"
fi

# Put your TV manager in the ROM; it installs itself at first boot (see KERNELSU.md).
apk="${KSU_MANAGER_APK:-$(dirname "$mk")/manager.apk}"
kdst="$TOP/vendor/shield-ksu"
if [ "${SHIELD_KSU:-1}" = 1 ] && [ -f "$mk" ] && [ -f "$apk" ]; then
    mkdir -p "$kdst" && cp "$here"/ksu-manager/{product.mk,install.sh,shield-ksu.rc} "$kdst/" &&
        cp "$apk" "$kdst/manager.bin" || die "cannot add the manager app"
    echo "KernelSU: adding your manager app to the ROM ($apk)"
else
    rm -f "$kdst/product.mk"
    echo "KernelSU: manager app not added to the ROM"
fi

# --- hardware video codec (Codec2) ---
"$here/codec2/apply-codec2.sh" "$TOP" || die "codec2 setup failed"

# Downloads NVIDIA's own firmware packages listed in the trees and extracts the needed files.
# That is several GB, so it is skipped unless the trees' extraction lists or scripts have changed.
stamp="$TOP/vendor/nvidia/.shield-extracted"
want="$(cat "$TOP"/device/nvidia/*/extract/* | sha256sum | cut -d' ' -f1)"
if [ "${SHIELD_EXTRACT:-0}" != 1 ] && [ "$(cat "$stamp" 2>/dev/null)" = "$want" ]; then
    echo "NVIDIA vendor files already extracted; skipping (SHIELD_EXTRACT=1 to redo)"
else
    rm -f "$stamp"
    mkdir -p "$TOP/.tmp" && TMPDIR="$TOP/.tmp" ./device/nvidia/foster/extract-files.sh || die "vendor file extraction failed"
    echo "$want" > "$stamp"
fi

# --- build ---
export USE_CCACHE=1 CCACHE_EXEC=/usr/bin/ccache CCACHE_DIR="$TOP/.ccache"
# one capped compiler cache for both trees when borrowing from another one
[ -n "$ref" ] && [ -d "$ref/.ccache" ] && CCACHE_DIR="$ref/.ccache"
mkdir -p "$CCACHE_DIR"
ccache -M 50G >/dev/null
if [ "${SHIELD_ONLY:-}" = codec2 ]; then
    [ "${SHIELD_CODEC2:-1}" != 0 ] || die "SHIELD_ONLY=codec2 needs the codec enabled"
    m com.android.hardware.media.c2.ffmpeg || die "codec build failed"
    echo "Codec package built. Run again without SHIELD_ONLY for the full image."
    exit 0
fi
# Both branches share one build tree, and files from one would otherwise end up in the other's images.
variant=standard
[ ! -d "$here/patches-ksu" ] || variant=ksu
if [ "$(cat "$TOP/out/.shield-variant" 2>/dev/null)" != "$variant" ]; then
    "$here/save-build.sh" || echo "No finished build to save"
    echo "Build type is now $variant: clearing the old images"
    m installclean || die "installclean failed"
    mkdir -p "$TOP/out" && echo "$variant" > "$TOP/out/.shield-variant" || die "cannot record the build type"
fi
echo "Build type: $variant"
# same as brunch, but -k keeps going after an error so one run reports as many as possible
m -k bacon || die "build failed (search the log for FAILED)"

out="$TOP/out/target/product/foster"
echo
echo "Built. Files for the Shield Pro 2019:"
ls -lh "$out"/lineage-23.2-*.zip "$out"/boot.img "$out"/recovery.img "$out"/install/mdarcy.dtb.img
