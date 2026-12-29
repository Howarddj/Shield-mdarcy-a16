# On-device decoder test
Put a static arm64 `ffmpeg-arm64` here (build from shield-a16-nvdec/ffmpeg-tegradrm with
`--extra-ldflags=-static` and the framemd5 muxer), then run `./run-tests.sh` with the Shield on adb.
Clips are ffmpeg test patterns; `.ref` files are software-decoded frame checksums.
