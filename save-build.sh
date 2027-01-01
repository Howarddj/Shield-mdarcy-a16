#!/usr/bin/env bash
# Copies the files needed to flash a Shield Pro 2019 out of the build tree, with checksums.
# Usage: ./save-build.sh [destination-folder]
# Default: a builds/<date-time> folder beside the build tree.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
die() { echo "ERROR: $*" >&2; exit 1; }

TOP="$(cat "$here/state/tree" 2>/dev/null)" || die "run build-shield-a16.sh first (no $here/state/tree)"
out="$TOP/out/target/product/foster"
zip="$(ls -t "$out"/lineage-23.2-*-foster.zip 2>/dev/null | head -n1)" || true
[ -n "$zip" ] || die "no finished build in $out"

files=("$zip" "$out/boot.img" "$out/recovery.img" "$out/install/mdarcy.dtb.img")
for f in "${files[@]}"; do
    [ -f "$f" ] || die "missing $f"
    # a build that is running, or failed part way, leaves images newer than the zip
    [ "$f" -nt "$zip" ] && die "$(basename "$f") is newer than the zip; finish a build first"
done
[ ! -f "$out/install/vbmeta_skip.img" ] || files+=("$out/install/vbmeta_skip.img")

variant="$(cat "$TOP/out/.shield-variant" 2>/dev/null)" || variant=""
dest="${1:-$(dirname "$TOP")/builds/$(date -r "$zip" +%Y%m%d-%H%M)${variant:+-$variant}}"
mkdir -p "$dest"
cp -p "${files[@]}" "$dest/"
(cd "$dest" && sha256sum -- "${files[@]##*/}" > SHA256SUMS && sha256sum --quiet -c SHA256SUMS) || die "copy check failed"
echo "Saved to $dest:"
ls -lh "$dest"
