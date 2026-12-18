#!/usr/bin/env python3
"""Smoke test for the bundled FFmpeg: 44.1 kHz stereo 16-bit WAV -> 48 kHz 24-bit WAV."""
import math, os, struct, subprocess, sys, tempfile, wave
ff = sys.argv[1]
d = tempfile.mkdtemp()
src, dst = os.path.join(d, 'in.wav'), os.path.join(d, 'out.wav')
with wave.open(src, 'wb') as w:
    w.setnchannels(2); w.setsampwidth(2); w.setframerate(44100)
    w.writeframes(b''.join(struct.pack('<hh', int(8000 * math.sin(2 * math.pi * 440 * i / 44100)),
                                        int(8000 * math.sin(2 * math.pi * 660 * i / 44100))) for i in range(44100)))
subprocess.run([ff, '-nostdin', '-hide_banner', '-loglevel', 'error', '-i', src, '-vn', '-map', '0:a:0',
                '-af', 'aresample=resampler=swr:filter_size=32:dither_method=triangular',
                '-ac', '2', '-ar', '48000', '-c:a', 'pcm_s24le', '-f', 'wav', dst], check=True)
with wave.open(dst) as w:
    assert (w.getframerate(), w.getnchannels(), w.getsampwidth()) == (48000, 2, 3), (w.getframerate(), w.getnchannels(), w.getsampwidth())
    assert abs(w.getnframes() - 48000) < 100, w.getnframes()
print('FFmpeg smoke test OK:', ff)
