<!-- Draft notes for the release ffmpeg-8.1.4-stillroom3 (used by the build workflow as the release text). -->
**ffmpeg 8.1.4 for Stillroom (`stillroom3`)**

The ffmpeg program bundled with the Stillroom desktop app, built by [`build.sh`](https://github.com/TeoVader/stillroom-ffmpeg/blob/ffmpeg-8.1.4-stillroom3/build.sh)
with the configuration in [`config.sh`](https://github.com/TeoVader/stillroom-ffmpeg/blob/ffmpeg-8.1.4-stillroom3/config.sh).

- ffmpeg **8.1.4**, unmodified, **LGPL 2.1 or later**: no GPL or nonfree parts (no `--enable-gpl`, `--enable-nonfree`,
  `--enable-version3`, no x264/x265).
- dav1d **1.5.5** (BSD-2-Clause) for AV1, linked statically.
- Encoders: only the operating system's (VideoToolbox on macOS, Media Foundation on Windows).
- New in `stillroom3`: audio for the on-device speech search. FFmpeg's native decoders for AAC, MP3/MP2, Opus,
  Vorbis, FLAC, ALAC, AC-3/E-AC-3, PCM and IMA ADPCM, the WAV/Ogg/MP3/FLAC/AAC demuxers, libswresample
  (`aresample`, `aformat`, `anull`, `atrim`) and raw float32 PCM output (`pcm_f32le` encoder and muxer, `wav` muxer).
  New in `stillroom3`: native `webm` muxer (`FF_MUXERS`) so Stillroom can remux screen recordings in bug reports without metadata or chapters (`cleanRecording()`). Still LGPL 2.1 or later, nothing nonfree. Video and audio decoding are unchanged from `stillroom2`.

### Files

| File | What it is |
|---|---|
| `ffmpeg-8.1.4-stillroom3-mac-arm64.tar.gz` | macOS 12+ Apple Silicon: `ffmpeg`, `BUILD.txt`, licences |
| `ffmpeg-8.1.4-stillroom3-win-x64.tar.gz` | Windows 10+ x64: `ffmpeg.exe`, `BUILD.txt`, licences |
| `ffmpeg-8.1.4.tar.xz` | exact ffmpeg source (official tarball, SHA-256 `8155bdaf…f0f04bac`) |
| `dav1d-1.5.5.tar.xz` | exact dav1d source (official tarball, SHA-256 `ca96b1d0…a390b3abf9e`) |
| `build.sh`, `config.sh` | build script and configuration |
| `LICENSE`, `THIRD_PARTY.md` | LGPL 2.1 text and third-party notices |
| `SHA256SUMS.txt` | checksums of every file above |

To rebuild the binaries identically, or to replace the ffmpeg inside Stillroom with your own build, see the
[README](https://github.com/TeoVader/stillroom-ffmpeg#readme).

---

ffmpeg 8.1.4 per Stillroom: LGPL 2.1 o successiva, senza parti GPL o nonfree, con dav1d 1.5.5 (BSD-2-Clause).
Novità di `stillroom3`: aggiunto il muxer nativo `webm` (LGPL) per la pulizia dei metadati nelle registrazioni delle segnalazioni bug (`cleanRecording()`); restano inclusi i decodificatori video e audio di `stillroom2`.
Binari, sorgenti esatti, script e configurazione di compilazione allegati. Istruzioni nel README.
