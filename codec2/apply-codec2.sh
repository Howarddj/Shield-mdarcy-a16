#!/usr/bin/env bash
# Wire the FFmpeg/envideo Codec2 service into a synced LineageOS 23.2 tree. Safe to rerun.
#   apply-codec2.sh <source-dir>
# SHIELD_CODEC2=0          leave the codec out (removes earlier edits)
# SHIELD_GRALLOC=gbm_mesa  also switch to the graphics allocator the codec was tested with
die() { echo "ERROR: $*" >&2; exit 1; }
here="$(cd "$(dirname "$0")" && pwd)"
TOP="${1:?usage: apply-codec2.sh <source-dir>}"
mk="$TOP/device/nvidia/tegra-common/tegra.mk"
dst="$TOP/device/mainline/common/optional/media-c2-hal_ffmpeg"
[ -f "$mk" ] || die "$mk not found (run breakfast first)"
anchor='^TARGET_GRAPHICS_ALLOCATOR_HAL ?='

sed -i '/^# shield-codec2 begin$/,/^# shield-codec2 end$/d' "$mk"
rm -rf "$dst"
gbm="$TOP/external/minigbm-upstream"
for f in $(ls -r "$here"/minigbm-patches/*.patch); do
    git -C "$gbm" apply --reverse --check "$f" >/dev/null 2>&1 && git -C "$gbm" apply --reverse "$f"
done
[ "${SHIELD_CODEC2:-1}" = 0 ] && { echo "Codec2: not included"; exit 0; }

for p in external/envideo external/ffmpeg external/ffmpeg_codec2; do
    [ -f "$TOP/$p/Android.bp" ] || die "$p missing (is .repo/local_manifests/shield-codec2.xml in place, then repo sync?)"
done
grep -q "$anchor" "$mk" || die "tegra.mk has changed: cannot find the allocator line"
cp -r "$here/media-c2-hal_ffmpeg" "$dst" || die "copy failed"

block='# shield-codec2 begin\nTARGET_MEDIA_C2_HAL := ffmpeg\n'
if [ "${SHIELD_GRALLOC:-stock}" = gbm_mesa ]; then
    for f in "$here"/minigbm-patches/*.patch; do
        git -C "$gbm" apply --reverse --check "$f" >/dev/null 2>&1 && continue
        git -C "$gbm" apply "$f" || die "allocator patch $(basename "$f") does not apply"
    done
    block+='TARGET_GRAPHICS_ALLOCATOR_HAL := minigbm-upstream\nTARGET_MINIGBM_PLATFORM := gbm_mesa\n'
fi
block+='# shield-codec2 end'
sed -i "/$anchor/a $block" "$mk" || die "cannot edit tegra.mk"
echo "Codec2: included (allocator: ${SHIELD_GRALLOC:-stock})"
