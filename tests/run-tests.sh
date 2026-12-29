#!/usr/bin/env bash
# Run on your PC with the Shield connected over adb (needs a userdebug build for "adb root").
# Decodes short clips on NVDEC and compares every frame with software-decoded checksums.
cd "$(dirname "$0")" || exit 1
command -v adb >/dev/null || { echo "adb not found (sudo pacman -S android-tools)"; exit 1; }
adb get-state >/dev/null 2>&1 || { echo "no device (check: adb devices)"; exit 1; }
adb root >/dev/null; adb wait-for-device
log="shield-results-$(date +%Y%m%d-%H%M%S).txt"
D=/data/local/tmp/nvdec-test
sh() { adb shell "$@" 2>&1 | tr -d '\r'; }
{
    echo "== system"; sh 'uname -r; getprop ro.lineage.version; getprop ro.product.device'
    echo "== render nodes"; sh 'for n in /sys/class/drm/renderD*; do echo "$n $(readlink $n/device/driver)"; done'
    echo "== kernel messages"; sh 'dmesg | grep -iE "nvdec|nvjpg|host1x|tegra-vic|power.?domain|genpd|falcon" | tail -60'
    adb shell mkdir -p $D >/dev/null
    adb push ffmpeg-arm64 *.mkv $D/ >/dev/null || echo "push failed"
    sh "chmod 755 $D/ffmpeg-arm64"
    echo "== decode tests"
    for ref in *.ref; do
        n=${ref%.ref}
        case $n in *10) p=p010le ;; *) p=nv12 ;; esac
        out=$(sh "cd $D && ./ffmpeg-arm64 -nostdin -v error -hwaccel nvtegra -hwaccel_output_format nvtegra -i $n.mkv -vf hwdownload,format=$p -f framemd5 $n.md5; echo rc=\$?")
        got=$(sh "cat $D/$n.md5 2>/dev/null" | grep -v '^#' | awk -F, '{gsub(/ /,"",$6); print $6}')
        total=$(wc -l < "$ref")
        same=$(paste -d' ' "$ref" <(echo "$got") | awk '$1==$2' | wc -l)
        if [ "$same" -eq "$total" ]; then echo "PASS $n ($total frames)"
        else echo "FAIL $n: $same of $total frames match"; echo "$out" | head -20; fi
    done
    echo "== 4K speed (needs 30 fps or more for this clip to play in real time)"
    sh "cd $D && ./ffmpeg-arm64 -nostdin -hide_banner -benchmark -stream_loop 19 -hwaccel nvtegra -hwaccel_output_format nvtegra -i hevc-4k10.mkv -f null - 2>&1 | grep -E 'frame=|bench|rror' | tail -4"
    echo "== kernel messages after tests"; sh 'dmesg | tail -30'
    sh "rm -rf $D"
} | tee "$log"
echo; echo "Saved to $log - send that file back."
