#!/bin/bash
# FOHstick – build a small, audio-only, LGPL FFmpeg (decode anything -> WAV)
# (c) 2026 fristik.eu
#
# Usage: build/ffmpeg.sh <target> <ffmpeg-src-dir> <out-file>
#   target: native | mac-arm64 | mac-x86_64 | win64
#
# Only FFmpeg's own (built-in) code is enabled – no external libraries and
# no --enable-gpl, so the resulting binary is LGPL-2.1-or-later.
set -euo pipefail
TARGET="$1"; SRC="$(cd "$2" && pwd)"; OUT="$3"
mkdir -p "$(dirname "$OUT")"
OUT="$(cd "$(dirname "$OUT")" && pwd)/$(basename "$OUT")"
JOBS="$( (nproc || sysctl -n hw.ncpu) 2>/dev/null || echo 2)"

COMMON=(
  --disable-everything --disable-autodetect --disable-debug --disable-doc
  --disable-ffplay --disable-ffprobe --disable-network --disable-iconv
  --disable-avdevice --disable-postproc --disable-swscale
  --enable-small --enable-static --disable-shared
  --enable-protocol=file,pipe
  --enable-demuxers --enable-parsers
  --enable-muxer=wav
  --enable-encoder=pcm_s16le,pcm_s24le,pcm_s32le,pcm_f32le
  --enable-filter=aresample,aformat,anull,pan,volume,atrim,asetpts,amerge,channelmap,channelsplit,join
  # audio decoders (globs are expanded by configure)
  --enable-decoder='pcm_*,adpcm_*,dsd_*,mp1*,mp2*,mp3*,aac*,ac3*,eac3*,alac,flac,vorbis,opus,wma*,ape,wavpack,tta,truehd,mlp,dca,atrac*,cook,ra_*,amrnb,amrwb,gsm*,qdm2,qdmc,nellymoser,speex,g723_1,g729,mace*,shorten,als,tak,mpc7,mpc8,sipr,imc,iac,twinvq,metasound,on2avc,evrc,qcelp,dolby_e,bmv_audio,dfpwm,dss_sp,dst,fastaudio,hca,hcom,interplay_dpcm,roq_dpcm,sol_dpcm,xan_dpcm,derf_dpcm,gremlin_dpcm,wady_dpcm,cbd2_dpcm,sdx2_dpcm,ftr,osq,rka,s302m,sonic,tak,vmdaudio,xma1,xma2,binkaudio*,smackaud,ws_snd1,8svx*,acelp.kelvin,apac,bonk,misc4,wavarc,aptx*,sbc,ilbc,comfortnoise,mpegh*'
)

case "$TARGET" in
  native)     EXTRA=() ;;
  mac-arm64)  EXTRA=(--arch=arm64 --target-os=darwin --enable-cross-compile --cc="clang -arch arm64" --extra-cflags="-mmacosx-version-min=11.0" --extra-ldflags="-arch arm64 -mmacosx-version-min=11.0") ;;
  mac-x86_64) EXTRA=(--arch=x86_64 --target-os=darwin --enable-cross-compile --cc="clang -arch x86_64" --disable-x86asm --extra-cflags="-mmacosx-version-min=10.14" --extra-ldflags="-arch x86_64 -mmacosx-version-min=10.14") ;;
  win64)      EXTRA=(--arch=x86_64 --target-os=mingw32 --enable-cross-compile --cross-prefix=x86_64-w64-mingw32- --disable-x86asm --extra-ldflags="-static -static-libgcc" --pkg-config=false) ;;
  *) echo "unknown target $TARGET"; exit 1 ;;
esac

BUILD="$(mktemp -d)"
cd "$BUILD"
"$SRC/configure" --prefix="$BUILD/inst" "${COMMON[@]}" "${EXTRA[@]}" > configure.log 2>&1 || { tail -40 configure.log; exit 1; }
BIN=ffmpeg; [ "$TARGET" = win64 ] && BIN=ffmpeg.exe
make -j"$JOBS" "$BIN" > make.log 2>&1 || { tail -40 make.log; exit 1; }
mkdir -p "$(dirname "$OUT")"
cp "$BIN" "$OUT"
case "$TARGET" in win64) x86_64-w64-mingw32-strip "$OUT" ;; *) strip "$OUT" 2>/dev/null || true ;; esac
echo "built $OUT ($(du -h "$OUT" | cut -f1))"
