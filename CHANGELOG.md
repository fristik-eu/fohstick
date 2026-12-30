# Changelog

## [1.2.1] – 2026-12-30

- macOS: administrator password is asked once when the app starts (not when formatting begins)
- macOS: if macOS blocks setting the exact cluster size (`newfs_msdos: Operation not permitted`), the drive is still formatted as FAT32 and the app explains how to enable Full Disk Access (with a button to open Settings)

## [1.2.0] – 2026-12-29

- New look matching the OneShow apps: charcoal dark / soft light theme, yellow `#FFC400` accent, header navigation, flat rounded cards, yellow primary button, red "danger" Format button, `FOHstick` wordmark and OneShow-style footer (`owner fristik.eu · apps@fristik.eu`)
- Same design on macOS and Windows

## [1.1.2] – 2026-12-18

- Windows: fixed all labels showing raw keys (a variable name clash in the script)
- Disclaimer: formatting = complete erase of the USB drive; author not responsible for data loss or damage – shown in the app (both languages), in the confirmation dialog, installer, LICENSE and README
- Installer: app logo on the wizard pages

## [1.1.1] – 2026-12-18

- **Windows: proper installer** `FOHstick-x.y.z-Setup.exe` – installs the app with FFmpeg inside, Start menu + desktop shortcut, uninstaller (no admin rights needed). The `.zip` is still available.
- Windows: fixed header logo (was shown as noise)
- Windows: fixed labels showing raw keys (e.g. `card_files`) instead of text
- Windows: footer logo now follows light/dark theme

## [1.1.0] – 2026-12-18

**Convert opens (almost) anything**
- New built-in decoder (small audio-only FFmpeg): MP3, WAV, FLAC, AIFF, M4A/AAC, ALAC, **WMA, OGG Vorbis, Opus, WebM**, AC3/E-AC3, DTS, APE, WavPack, TTA, MP2, AMR, CAF, W64 – and the audio track of video files (MP4, MOV, MKV, WebM)
- The real format is detected from the file content, not the extension – e.g. a WebM file named `.mp3` converts fine
- High-quality resampling with dither when reducing to 16 bit
- Windows: conversion runs `ffmpeg.exe` directly; the GitHub update check runs inside the app – no hidden helper processes (fewer antivirus false alarms)

## [1.0.1] – 2026-11-24

- **macOS:** fixed live language switching (SK / EN) – texts now update immediately.

## [1.0.0] – 2026-11-23

First public release of **FOHstick**.

**Convert**
- MP3, WAV, FLAC, AIFF, AAC/M4A → WAV 44.1 / 48 / 96 kHz, 16 / 24 bit, mono / stereo
- Batch conversion, drag & drop, originals kept

**Format**
- Presets for 13 console families (Yamaha, Behringer / Midas, Allen & Heath, Soundcraft, DiGiCo)
- Custom mode: FAT32 / exFAT / FAT16, cluster size, partition size
- FAT32 on drives larger than 32 GB (also on Windows)
- Only external drives listed, system disk protected

**App**
- macOS (Apple Silicon & Intel) and Windows 10 / 11
- Light / Dark / Auto theme
- Slovak / English, switchable live
- Console list and update check loaded from GitHub
