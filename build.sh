#!/usr/bin/env bash
# Builds the ffmpeg bundled with Stillroom from pinned, checksum-verified sources (config.sh).
# https://github.com/TeoVader/stillroom-ffmpeg
#
#   bash build.sh <target> [out-dir]
#
# target: win-x64 / win-arm64 (cross-compiled on Linux x86_64 with llvm-mingw: WSL is fine), mac-arm64 / mac-x64 (on a Mac with
# the Xcode command line tools), linux-x64 (development and tests only, no
# hardware encoder). out-dir defaults to out/<target> next to this script (ignored by git).
# Needs: curl, tar, xz, make, a C compiler for the host, python3, ninja, pkg-config. Downloads go to a temporary folder
# (FF_WORK to choose it) that is removed at the end unless FF_KEEP=1.
# The result: ffmpeg (or ffmpeg.exe), BUILD.txt (versions, sources, configure line), the LGPL 2.1 text and the dav1d
# licence. The build is LGPL 2.1 or later: the script stops if configure says otherwise.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=config.sh
. "$HERE/config.sh"

TARGET="${1:-}"
case "$TARGET" in win-x64|win-arm64|mac-arm64|mac-x64|linux-x64) ;; *) echo "target: win-x64 | win-arm64 | mac-arm64 | mac-x64 | linux-x64" >&2; exit 2 ;; esac
OUT="${2:-$HERE/out/$TARGET}"
JOBS="${JOBS:-4}"
WORK="${FF_WORK:-$(mktemp -d)}"
mkdir -p "$WORK/src" "$WORK/tools" "$WORK/prefix" "$OUT"
OUT="$(cd "$OUT" && pwd)"
cleanup() { if [ "${FF_KEEP:-0}" != 1 ]; then rm -rf "$WORK"; fi; }
trap cleanup EXIT

sha256() { if command -v sha256sum >/dev/null; then sha256sum "$1" | cut -d' ' -f1; else shasum -a 256 "$1" | cut -d' ' -f1; fi; }
# fetch <url> <sha256>: downloads once into $WORK/src and checks the checksum; prints the file path (call it as
# F=$(fetch …): an assignment stops the script on a failure, an argument would not)
fetch() {
  local f="$WORK/src/$(basename "$1")"
  [ -f "$f" ] || curl -fsSL --retry 3 -o "$f" "$1"
  local got; got="$(sha256 "$f")"
  if [ "$got" != "$2" ]; then echo "checksum mismatch for $1: $got (expected $2)" >&2; exit 1; fi
  echo "$f"
}
unpack() { tar -xf "$1" -C "$WORK/src"; }
# quiet <command…>: runs a noisy build step with its output in $WORK/step.log; if it fails, prints that log and stops.
# (meson, ninja and configure write their errors to stdout: sending it to /dev/null left an empty log and exit 1)
quiet() { "$@" >"$WORK/step.log" 2>&1 || { cat "$WORK/step.log" >&2; echo "failed: $*" >&2; exit 1; }; }

for t in curl tar make python3 ninja pkg-config; do command -v "$t" >/dev/null || { echo "missing tool: $t" >&2; exit 1; }; done

# --- host tools: nasm (x86 assembly of ffmpeg and dav1d), meson (dav1d) ---------------------------------------------
case "$TARGET" in *-x64)
  F=$(fetch "$NASM_URL" "$NASM_SHA256"); unpack "$F"
  (cd "$WORK/src/$(basename "$NASM_URL" .tar.xz)" && quiet ./configure --prefix="$WORK/tools" && quiet make && quiet make install)
  export PATH="$WORK/tools/bin:$PATH" ;;
esac
F=$(fetch "$MESON_URL" "$MESON_SHA256"); unpack "$F"
MESON=(python3 "$WORK/src/$(basename "$MESON_URL" .tar.gz)/meson.py")

# --- toolchain ----------------------------------------------------------------------------------------------------
CROSS_FILE=""
FF_TARGET=()
FF_EXTRA=()
EXE=ffmpeg
case "$TARGET" in
  win-x64|win-arm64)
    F=$(fetch "$LLVM_MINGW_URL" "$LLVM_MINGW_SHA256"); tar -xf "$F" -C "$WORK/tools"
    export PATH="$(echo "$WORK"/tools/llvm-mingw-*/bin):$PATH"
    ARCH=$([ "$TARGET" = win-arm64 ] && echo aarch64 || echo x86_64)
    P="$ARCH-w64-mingw32"
    CROSS_FILE="$WORK/cross.txt"
    printf '%s\n' "[binaries]" "c = '$P-clang'" "ar = '$P-ar'" "strip = '$P-strip'" "windres = '$P-windres'" \
      "[host_machine]" "system = 'windows'" "cpu_family = '$ARCH'" "cpu = '$ARCH'" "endian = 'little'" > "$CROSS_FILE"
    FF_TARGET=(--enable-cross-compile --target-os=mingw32 --arch="$ARCH" --cross-prefix="$P-" --cc="$P-clang" --cxx="$P-clang++"
      --nm=llvm-nm --ar=llvm-ar --ranlib=llvm-ranlib --strip=llvm-strip --windres="$P-windres" --extra-ldflags=-static)
    # (Media Foundation encoders need the D3D11 types since ffmpeg 8)
    FF_EXTRA=(--enable-mediafoundation --enable-d3d11va --enable-encoder="$FF_ENCODERS_WIN")
    EXE=ffmpeg.exe ;;
  mac-arm64|mac-x64)
    ARCH=$([ "$TARGET" = mac-arm64 ] && echo arm64 || echo x86_64)
    FLAGS="-arch $ARCH -mmacosx-version-min=12.0"
    export CFLAGS="$FLAGS" LDFLAGS="$FLAGS"
    if [ "$(uname -m)" != "$ARCH" ]; then
      CROSS_FILE="$WORK/cross.txt"
      printf '%s\n' "[binaries]" "c = 'clang'" "ar = 'ar'" "strip = 'strip'" "[built-in options]" "c_args = ['-arch', '$ARCH', '-mmacosx-version-min=12.0']" \
        "c_link_args = ['-arch', '$ARCH', '-mmacosx-version-min=12.0']" "[host_machine]" "system = 'darwin'" \
        "cpu_family = '$([ "$ARCH" = arm64 ] && echo aarch64 || echo x86_64)'" "cpu = '$ARCH'" "endian = 'little'" > "$CROSS_FILE"
      FF_TARGET=(--enable-cross-compile --target-os=darwin --arch="$ARCH")
    fi
    FF_TARGET+=(--extra-cflags="$FLAGS" --extra-ldflags="$FLAGS")
    FF_EXTRA=(--enable-videotoolbox --enable-encoder="$FF_ENCODERS_MAC" --enable-hwaccel="$FF_HWACCELS_MAC") ;;
  linux-x64) ;;
esac

# --- dav1d (static) -----------------------------------------------------------------------------------------------
F=$(fetch "$DAV1D_URL" "$DAV1D_SHA256"); unpack "$F"
DAV1D_SRC="$WORK/src/dav1d-$DAV1D_VERSION"
quiet "${MESON[@]}" setup "$WORK/dav1d-build" "$DAV1D_SRC" ${CROSS_FILE:+--cross-file "$CROSS_FILE"} --prefix="$WORK/prefix" --libdir=lib \
  --buildtype=release --default-library=static -Denable_tools=false -Denable_tests=false -Denable_examples=false
quiet ninja -C "$WORK/dav1d-build" -j "$JOBS" install
export PKG_CONFIG_PATH="$WORK/prefix/lib/pkgconfig"
export PKG_CONFIG_LIBDIR="$WORK/prefix/lib/pkgconfig"

# --- ffmpeg -------------------------------------------------------------------------------------------------------
F=$(fetch "$FFMPEG_URL" "$FFMPEG_SHA256"); unpack "$F"
cd "$WORK/src/ffmpeg-$FFMPEG_VERSION"
CONFIGURE=(--extra-version="$BUILD_REV" --disable-everything --disable-autodetect --disable-programs --enable-ffmpeg
  --disable-doc --disable-debug --disable-network --enable-static --disable-shared --pkg-config=pkg-config --pkg-config-flags=--static
  --enable-libdav1d
  --enable-demuxer="$FF_DEMUXERS" --enable-decoder="$FF_DECODERS" --enable-parser="$FF_PARSERS" --enable-filter="$FF_FILTERS"
  --enable-muxer="$FF_MUXERS" --enable-protocol="$FF_PROTOCOLS"
  --enable-swresample --enable-encoder="$FF_ENCODERS_AUDIO,$FF_ENCODERS_RAW"
  "${FF_EXTRA[@]}")
quiet ./configure "${FF_TARGET[@]}" "${CONFIGURE[@]}"
cp "$WORK/step.log" "$WORK/configure.out"
grep -q '^License: LGPL version 2.1 or later' "$WORK/configure.out" || { echo "not an LGPL 2.1+ configuration" >&2; grep '^License' "$WORK/configure.out" >&2; exit 1; }
make -j"$JOBS" >/dev/null
case "$TARGET" in win-*) llvm-strip "$EXE" ;; *) strip "$EXE" ;; esac

cp "$EXE" "$OUT/$EXE"
cp COPYING.LGPLv2.1 "$OUT/LICENSE-ffmpeg-LGPL-2.1.txt"
cp "$DAV1D_SRC/COPYING" "$OUT/LICENSE-dav1d.txt"
{
  echo "ffmpeg $FFMPEG_VERSION ($BUILD_REV) for $TARGET, built by build.sh of https://github.com/TeoVader/stillroom-ffmpeg"
  echo "License: LGPL version 2.1 or later (no GPL or nonfree parts). dav1d $DAV1D_VERSION: BSD-2-Clause."
  echo "Source: $FFMPEG_URL (sha256 $FFMPEG_SHA256)"
  echo "dav1d source: $DAV1D_URL (sha256 $DAV1D_SHA256)"
  echo "Configure: ${CONFIGURE[*]}"
  echo "Toolchain: ${FF_TARGET[*]:-host compiler}"
  echo "Binary sha256: $(sha256 "$OUT/$EXE")"
} > "$OUT/BUILD.txt"
cat "$OUT/BUILD.txt"
