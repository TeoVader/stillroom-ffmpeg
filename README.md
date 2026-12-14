# stillroom-ffmpeg

The **ffmpeg** program bundled with the Stillroom desktop app, and everything needed to rebuild it: the exact
sources, the build script, the configuration. *[Italiano più sotto](#italiano).*

Stillroom is a separate, closed-source application. It does **not** link to ffmpeg: it ships ffmpeg as a stand-alone
executable and starts it as a separate process, with a list of command-line arguments, to read camera and editing
formats that Chromium does not show (ProRes, DNxHD/DNxHR, CineForm, 4:2:2 10-bit H.264/HEVC, MXF, AVI, AVCHD…), and
to turn a video's sound into raw 16 kHz mono PCM for the on-device speech search.

## What the binary is

| | |
|---|---|
| ffmpeg | **8.1.4**, unmodified (no patches), licence **LGPL 2.1 or later** |
| Build revision | `stillroom2` (shown by `ffmpeg -version` as `8.1.4-stillroom2`); `stillroom1` was video only |
| dav1d | **1.5.5** (AV1 decoder, **BSD-2-Clause**), linked statically |
| GPL / nonfree parts | **none**: no `--enable-gpl`, `--enable-nonfree`, `--enable-version3`, no x264/x265 |
| Targets | `mac-arm64` (macOS 12+, Apple Silicon), `win-x64` (Windows 10+, x86-64); `mac-x64` and `linux-x64` build too |

The build is a decoder-only ffmpeg: a short list of demuxers, decoders and parsers, the `scale`, `format`, `null`,
`setsar` and `bwdif` filters, the MP4 muxer, and **only the operating system's own H.264/HEVC encoders**
(VideoToolbox on macOS, Media Foundation on Windows).

Audio (since `stillroom2`), for the speech search only: FFmpeg's own native decoders for AAC (also LATM), MP3/MP2,
Opus, Vorbis, FLAC, ALAC, AC-3/E-AC-3, PCM (16/24/32-bit integer big and little endian, 32/64-bit float, A-law,
µ-law) and IMA ADPCM (QuickTime); the WAV, Ogg, MP3, FLAC and raw AAC demuxers (MOV/MP4, Matroska/WebM, MXF, AVI and
MPEG-TS/PS were already there); libswresample with the `aresample`, `aformat`, `anull` and `atrim` filters; the
`pcm_f32le` encoder with the raw `pcm_f32le` (`-f f32le`) and `wav` muxers. No external audio library and nothing nonfree: every
audio decoder is part of FFmpeg's LGPL code. [`tests/smoke.sh`](tests/smoke.sh) checks every build with the
fixtures in [`tests/fixtures`](tests/fixtures). `build.sh` stops if ffmpeg's `configure` does not report
`License: LGPL version 2.1 or later`. The full lists are in [`config.sh`](config.sh).

### Exact configure line

Common to every target:

```
--extra-version=stillroom2 --disable-everything --disable-autodetect --disable-programs --enable-ffmpeg
--disable-doc --disable-debug --disable-network --enable-static --disable-shared --pkg-config=pkg-config
--pkg-config-flags=--static --enable-libdav1d
--enable-demuxer=mov,mxf,matroska,avi,mpegts,mpegps,wav,ogg,mp3,flac,aac
--enable-decoder=prores,dnxhd,cfhd,h264,hevc,libdav1d,mpeg2video,mpeg4,mjpeg,dvvideo,vp8,vp9,v210,v410,r210,rawvideo,qtrle,png,jpeg2000,aac,aac_latm,mp3,mp3float,mp2,mp2float,opus,vorbis,flac,alac,ac3,eac3,pcm_s16le,pcm_s16be,pcm_s24le,pcm_s24be,pcm_s32le,pcm_s32be,pcm_f32le,pcm_f32be,pcm_f64le,pcm_alaw,pcm_mulaw,adpcm_ima_qt
--enable-parser=h264,hevc,av1,mpeg4video,mpegvideo,mjpeg,dnxhd,prores,vp8,vp9,png,jpeg2000,aac,aac_latm,mpegaudio,opus,vorbis,flac,ac3
--enable-filter=scale,format,null,setsar,bwdif,aresample,aformat,anull,atrim
--enable-muxer=mp4,null,pcm_f32le,wav
--enable-protocol=file,pipe
--enable-swresample --enable-encoder=pcm_f32le
```

macOS adds `--enable-videotoolbox --enable-encoder=h264_videotoolbox,hevc_videotoolbox
--enable-hwaccel=h264_videotoolbox,hevc_videotoolbox,prores_videotoolbox,mpeg2_videotoolbox,vp9_videotoolbox`
(and `-arch <arch> -mmacosx-version-min=12.0`).
Windows adds `--enable-mediafoundation --enable-d3d11va --enable-encoder=h264_mf,hevc_mf`, cross-compiled with
llvm-mingw (`--target-os=mingw32 --arch=x86_64 --extra-ldflags=-static`). Every binary carries the line it was built
with in `BUILD.txt`.

## Sources

The exact sources are the official release tarballs, checked by SHA-256 before every build:

| Component | Tarball | SHA-256 |
|---|---|---|
| ffmpeg 8.1.4 | <https://ffmpeg.org/releases/ffmpeg-8.1.4.tar.xz> | `8155bdaf6640bfcec206d543a152832d1737a225eb64edf7d9e4f912f0f04bac` |
| dav1d 1.5.5 | <https://downloads.videolan.org/pub/videolan/dav1d/1.5.5/dav1d-1.5.5.tar.xz> | `ca96b1d0ba3f01f55de7231d775892b64994ba061aaeeaaa4f662a390b3abf9e` |

Both tarballs are also attached, unchanged, to each [release](https://github.com/TeoVader/stillroom-ffmpeg/releases)
of this repository, next to the binaries, `build.sh`, `config.sh` and `SHA256SUMS.txt`, so the source stays available
even if the upstream links move. Build tools (not shipped): nasm 3.01, meson 1.12.1, llvm-mingw 20261117 (Windows);
their URLs and checksums are in `config.sh` too.

## Rebuild it

Needs: `curl`, `tar`, `xz`, `make`, a host C compiler, `python3`, `ninja`, `pkg-config`.

```sh
git clone https://github.com/TeoVader/stillroom-ffmpeg
cd stillroom-ffmpeg
bash build.sh win-x64      # on Linux x86-64 (WSL works): cross-compiled with llvm-mingw
bash build.sh mac-arm64    # on a Mac with the Xcode command line tools (brew install ninja pkgconf)
```

The result is in `out/<target>/`: `ffmpeg` (or `ffmpeg.exe`), `BUILD.txt`, `LICENSE-ffmpeg-LGPL-2.1.txt` and
`LICENSE-dav1d.txt`. `JOBS=<n>` sets the parallel jobs, `FF_WORK=<dir>` the download folder, `FF_KEEP=1` keeps it.
The [`build`](.github/workflows/build.yml) workflow runs the same script on GitHub's macOS and Ubuntu runners; the
release binaries come from that workflow, from the commit the release tag points to.

You are free to change `config.sh` or the ffmpeg sources and build your own version: the LGPL gives you that right.

## Replace the ffmpeg inside Stillroom

ffmpeg is a separate file inside the app. To use your own build, replace that file with one of the same name:

- **macOS**: `Stillroom.app/Contents/Resources/ffmpeg/ffmpeg`. Editing the bundle breaks Stillroom's signature: after
  replacing the file, re-sign the app for your own use, e.g. `codesign --force --deep --sign - /Applications/Stillroom.app`.
- **Windows**: `<install folder>\resources\ffmpeg\ffmpeg.exe` (by default under
  `%LOCALAPPDATA%\Programs\Stillroom`).

Stillroom only uses ffmpeg's command line. A replacement must accept the usual options (`-i`, `-t`, `-map`, `-vf`,
`-c:v`, `-f mp4`, `-progress pipe:1`, `-hwaccel videotoolbox` on macOS; for the speech search `-map 0:a:0 -ac 1 -ar 16000
-f f32le pipe:1`) and include an H.264 encoder Stillroom knows:
`h264_videotoolbox` on macOS, `h264_mf` on Windows. An app update installs Stillroom's own build again.

## Licences

- This repository (scripts and configuration): **LGPL 2.1**, see [`LICENSE`](LICENSE).
- ffmpeg: LGPL 2.1 or later. dav1d: BSD-2-Clause. Details and notices: [`THIRD_PARTY.md`](THIRD_PARTY.md).

Source requests and questions about this build: open an
[issue](https://github.com/TeoVader/stillroom-ffmpeg/issues) here.

FFmpeg is a trademark of Fabrice Bellard, originator of the FFmpeg project. This project is not affiliated with or
endorsed by the FFmpeg project.

---

## Italiano

Il programma **ffmpeg** incluso nell'app desktop Stillroom e tutto quello che serve per ricostruirlo: i sorgenti
esatti, lo script di compilazione, la configurazione.

Stillroom è un'applicazione separata a codice chiuso. **Non** collega ffmpeg come libreria: lo include come
eseguibile a sé e lo avvia come processo separato, con una lista di argomenti, per leggere i formati delle videocamere
e del montaggio che Chromium non mostra (ProRes, DNxHD/DNxHR, CineForm, H.264/HEVC 4:2:2 a 10 bit, MXF, AVI, AVCHD…), e
per estrarre l'audio come PCM grezzo 16 kHz mono per la ricerca nel parlato fatta sul dispositivo.

### Cos'è il binario

- ffmpeg **8.1.4**, senza modifiche (nessuna patch), licenza **LGPL 2.1 o successiva**; revisione `stillroom2` (`stillroom1` era
  solo video).
- dav1d **1.5.5** (decodificatore AV1, **BSD-2-Clause**), collegato staticamente.
- **Nessuna** parte GPL o nonfree: niente `--enable-gpl`, `--enable-nonfree`, `--enable-version3`, niente x264/x265.
- Solo decodificatori, demuxer, i filtri `scale`/`format`/`null`/`setsar`/`bwdif`, il muxer MP4 e i soli codificatori
  del sistema (VideoToolbox sul Mac, Media Foundation su Windows).
- Audio (da `stillroom2`), solo per la ricerca nel parlato: i decodificatori nativi di FFmpeg per AAC, MP3/MP2, Opus,
  Vorbis, FLAC, ALAC, AC-3/E-AC-3, PCM e IMA ADPCM, i demuxer WAV/Ogg/MP3/FLAC/AAC, libswresample con i filtri
  `aresample`/`aformat`/`anull`/`atrim` e l'uscita `pcm_f32le` (muxer `pcm_f32le`, cioè `-f f32le`, e `wav`). Nessuna libreria audio esterna, niente
  nonfree. `tests/smoke.sh` prova ogni build con le fixture in `tests/fixtures`. Configurazione completa in [`config.sh`](config.sh)
  e sopra («Exact configure line»); ogni binario la riporta in `BUILD.txt`. `build.sh` si ferma se `configure` non
  dice «LGPL version 2.1 or later».

### Sorgenti

I sorgenti esatti sono i tarball ufficiali, verificati con SHA-256 prima di ogni compilazione (tabella «Sources»
sopra): ffmpeg da <https://ffmpeg.org/releases/ffmpeg-8.1.4.tar.xz>, dav1d da
<https://downloads.videolan.org/pub/videolan/dav1d/1.5.5/dav1d-1.5.5.tar.xz>. Sono anche allegati, identici, a ogni
[release](https://github.com/TeoVader/stillroom-ffmpeg/releases) di questo repository insieme ai binari, a `build.sh`,
`config.sh` e `SHA256SUMS.txt`.

### Ricostruirlo

```sh
git clone https://github.com/TeoVader/stillroom-ffmpeg
cd stillroom-ffmpeg
bash build.sh win-x64      # su Linux x86-64 (anche WSL)
bash build.sh mac-arm64    # su un Mac con gli strumenti a riga di comando di Xcode
```

Il risultato è in `out/<target>/`. I binari delle release vengono dal workflow [`build`](.github/workflows/build.yml),
che usa lo stesso script, dal commit a cui punta il tag della release. Puoi modificare `config.sh` o i sorgenti di
ffmpeg e compilare la tua versione: la LGPL te lo permette.

### Sostituirlo dentro Stillroom

ffmpeg è un file separato dentro l'app: basta sostituirlo con uno con lo stesso nome.

- **Mac**: `Stillroom.app/Contents/Resources/ffmpeg/ffmpeg`. Modificare il pacchetto invalida la firma: dopo la
  sostituzione rifirma l'app per uso personale, per esempio `codesign --force --deep --sign - /Applications/Stillroom.app`.
- **Windows**: `<cartella di installazione>\resources\ffmpeg\ffmpeg.exe` (di solito in
  `%LOCALAPPDATA%\Programs\Stillroom`).

Stillroom usa solo la riga di comando di ffmpeg: la versione sostitutiva deve accettare le opzioni consuete e avere
un codificatore H.264 che Stillroom conosce (`h264_videotoolbox` sul Mac, `h264_mf` su Windows). Un aggiornamento
dell'app rimette la build di Stillroom.

### Licenze e contatti

Questo repository: LGPL 2.1 ([`LICENSE`](LICENSE)). ffmpeg: LGPL 2.1 o successiva; dav1d: BSD-2-Clause
([`THIRD_PARTY.md`](THIRD_PARTY.md)). Per richieste del sorgente o domande su questa build apri una
[issue](https://github.com/TeoVader/stillroom-ffmpeg/issues).
