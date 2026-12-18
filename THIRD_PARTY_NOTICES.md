# Third-party software

## FFmpeg

FOHstick includes a small, audio-only build of **FFmpeg 7.1.1** (`ffmpeg` / `ffmpeg.exe`)
that it uses to decode audio files.

- Website: https://ffmpeg.org
- Exact source code used: https://github.com/FFmpeg/FFmpeg/tree/n7.1.1
- License: **GNU Lesser General Public License v2.1 or later** – see
  [`licenses/FFmpeg-LGPL-2.1.txt`](licenses/FFmpeg-LGPL-2.1.txt)
- Build script with the exact configuration: [`build/ffmpeg.sh`](build/ffmpeg.sh)
  (only FFmpeg's own code, no external libraries, no `--enable-gpl`)

FFmpeg is a trademark of Fabrice Bellard, originator of the FFmpeg project.
FOHstick calls FFmpeg as a separate program; you may replace the bundled
binary with your own build of FFmpeg.
