# Third-party software

The ffmpeg binaries published by this repository contain the following software. Each binary also carries
`LICENSE-ffmpeg-LGPL-2.1.txt`, `LICENSE-dav1d.txt` and `BUILD.txt` next to it.

## FFmpeg 8.1.4: LGPL-2.1-or-later

- Source: <https://ffmpeg.org/releases/ffmpeg-8.1.4.tar.xz>
  (SHA-256 `8155bdaf6640bfcec206d543a152832d1737a225eb64edf7d9e4f912f0f04bac`), also attached to each release here.
- Built without modifications and without GPL or nonfree parts (no `--enable-gpl`, `--enable-nonfree` or
  `--enable-version3`); `configure` reports `License: LGPL version 2.1 or later`. The audio decoders (AAC, MP3,
  Opus, Vorbis, FLAC, ALAC, AC-3, PCM…) and libswresample are FFmpeg's own LGPL code: no external audio library.
- Licence: GNU Lesser General Public License, version 2.1 or (at your option) any later version. Full text:
  [`LICENSE`](LICENSE).
- FFmpeg is a trademark of Fabrice Bellard, originator of the FFmpeg project. <https://ffmpeg.org>

## dav1d 1.5.5: BSD-2-Clause

- Source: <https://downloads.videolan.org/pub/videolan/dav1d/1.5.5/dav1d-1.5.5.tar.xz>
  (SHA-256 `ca96b1d0ba3f01f55de7231d775892b64994ba061aaeeaaa4f662a390b3abf9e`), linked statically into ffmpeg as the
  AV1 decoder.

```
Copyright © 2018-2025, VideoLAN and dav1d authors
All rights reserved.

Redistribution and use in source and binary forms, with or without
modification, are permitted provided that the following conditions are met:

1. Redistributions of source code must retain the above copyright notice, this
   list of conditions and the following disclaimer.

2. Redistributions in binary form must reproduce the above copyright notice,
   this list of conditions and the following disclaimer in the documentation
   and/or other materials provided with the distribution.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS" AND
ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED
WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT OWNER OR CONTRIBUTORS BE LIABLE FOR
ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES
(INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES;
LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND
ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
(INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS
SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
```

## Toolchain runtime (Windows only)

The Windows binary is linked statically (`-static`) with llvm-mingw 20261117
(<https://github.com/mstorsjo/llvm-mingw>), which adds small parts of its runtime to the executable:
the mingw-w64 CRT and headers (<https://www.mingw-w64.org>, mostly public domain and permissive licences, see
`COPYING.MinGW-w64-runtime` in its source) and the LLVM compiler-rt builtins (Apache-2.0 WITH LLVM-exception,
<https://llvm.org/LICENSE.txt>). The macOS binary links only to the operating system's libraries (`/usr/lib`,
`/System/Library`), which the build checks with `otool -L`.

## Build tools (not shipped)

nasm 3.01 (BSD-2-Clause), meson 1.12.1 (Apache-2.0) and llvm-mingw are used only to compile. URLs and checksums are
in [`config.sh`](config.sh).
