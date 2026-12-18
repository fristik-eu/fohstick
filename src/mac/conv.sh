#!/bin/bash
# FOHstick – convert any audio file to WAV.  (c) 2026 fristik.eu
# Usage: conv.sh <channels 1|2> <bits 16|24> <rate 44100|48000|96000> <file>
# Prints the output path on success.
ch="$1"; bits="$2"; rate="$3"; f="$4"
case "$rate" in 44100) suf="_44k1" ;; 96000) suf="_96k" ;; *) rate=48000; suf="_48k" ;; esac
case "$bits" in 16) ;; *) bits=24 ;; esac
case "$ch" in 1) ;; *) ch=2 ;; esac
b="${f%.*}"; o="${b}${suf}.wav"; n=2
while [ -e "$o" ]; do o="${b}${suf}_${n}.wav"; n=$((n+1)); done

D="$(cd "$(dirname "$0")" && pwd)"
FF="$D/ffmpeg"
if [ -x "$FF" ]; then
  if "$FF" -nostdin -hide_banner -loglevel error -i "$f" -vn -map 0:a:0 \
       -af "aresample=resampler=swr:filter_size=32:dither_method=triangular" \
       -ac "$ch" -ar "$rate" -c:a "pcm_s${bits}le" -f wav "$o" 2>/tmp/fohstick_conv.err; then
    echo "$o"; exit 0
  fi
  rm -f "$o"
fi

# fallback: macOS built-in converter (MP3, WAV, AIFF, M4A, FLAC, CAF)
fmt="LEI${bits}@${rate}"
if /usr/bin/afconvert -f WAVE -d "$fmt" -c "$ch" --mix --src-complexity bats -r 127 "$f" "$o" 2>/dev/null \
 || /usr/bin/afconvert -f WAVE -d "$fmt" -c "$ch" --mix "$f" "$o" 2>/dev/null \
 || /usr/bin/afconvert -f WAVE -d "$fmt" -c "$ch" "$f" "$o" 2>/dev/null; then
  echo "$o"
else
  rm -f "$o"
  [ -s /tmp/fohstick_conv.err ] && head -c 300 /tmp/fohstick_conv.err >&2
  exit 1
fi
