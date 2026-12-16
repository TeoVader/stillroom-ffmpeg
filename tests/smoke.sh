#!/usr/bin/env bash
# Smoke test of a built ffmpeg: decodes the audio fixtures in tests/fixtures the way Stillroom's speech search does
# (first audio track, mono, 16 kHz, raw float32 on stdout) and checks the output length.
#
#   bash tests/smoke.sh <path/to/ffmpeg> [wrapper…]
#
# wrapper: a command to run the binary with, e.g. `wine` for ffmpeg.exe on Linux.
# Every fixture is 1 s of a 440 Hz tone (made with a full ffmpeg, see tests/README.md): 1 s at 16 kHz mono float32 is
# 64000 bytes. Lossy codecs keep a few frames of padding, so the check allows ±3%.
set -euo pipefail

FF="$1"; shift
WRAP=("$@")
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FIX="$HERE/fixtures"
fail=0

# ffmpeg with Stillroom's arguments (app/src/main/speech.js pcmArgs): pcm <file> [-ss s] [-t s]
pcm() {
  local f="$1" ss="${2:-}" t="${3:-}"
  local args=(-hide_banner -nostdin -nostats -loglevel error)
  [ -n "$ss" ] && args+=(-ss "$ss")
  args+=(-i "file:$f")
  [ -n "$t" ] && args+=(-t "$t")
  args+=(-map 0:a:0 -vn -sn -dn -ac 1 -ar 16000 -f f32le pipe:1)
  ${WRAP[@]+"${WRAP[@]}"} "$FF" "${args[@]}"
}

# check <name> <bytes> <expected> <tolerance>
check() {
  local d=$(( $2 - $3 )); d=${d#-}
  if [ "$d" -le "$4" ]; then echo "ok   $1: $2 bytes"; else echo "FAIL $1: $2 bytes, expected $3 ±$4"; fail=1; fi
}

for f in aac.mp4 pcm_s24le.mov alac.m4a ac3.mkv opus.webm mp3.mp3 vorbis.ogg flac.flac s16le.wav; do
  n=$(pcm "$FIX/$f" | wc -c | tr -d ' ') || n=0
  check "$f" "$n" 64000 1920
  # -ss before -i and -t after it (inserts the atrim filter): half a second
  n=$(pcm "$FIX/$f" 0.25 0.5 | wc -c | tr -d ' ') || n=0
  check "$f -ss 0.25 -t 0.5" "$n" 32000 960
done

# a video without sound: ffmpeg must fail with the message speech.js recognises (NO_AUDIO_RE)
if err=$(pcm "$FIX/video-only.mp4" 2>&1 >/dev/null); then
  echo "FAIL video-only.mp4: ffmpeg succeeded"; fail=1
elif echo "$err" | grep -Eqi 'Stream map .* matches no streams|Output file .* does not contain any stream|No audio'; then
  echo "ok   video-only.mp4: no audio track reported"
else
  echo "FAIL video-only.mp4: unexpected error: $err"; fail=1
fi

# WebM metadata-strip remux (stillroom3: cleanRecording() in app/src/main/main.js)
tmp_webm="$HERE/.smoke-webm-$$.webm"
trap 'rm -f "$tmp_webm"' EXIT
if ${WRAP[@]+"${WRAP[@]}"} "$FF" -hide_banner -nostdin -loglevel error -i "file:$FIX/opus.webm" -map 0:a:0 -c copy -map_metadata -1 -map_chapters -1 -fflags +bitexact -f webm -y "file:$tmp_webm"; then
  magic=$(od -An -tx1 -N4 "$tmp_webm" | tr -d ' \n')
  if [ "$magic" = "1a45dfa3" ]; then
    echo "ok   webm muxer remux: EBML header ok"
  else
    echo "FAIL webm muxer remux: bad header ($magic)"; fail=1
  fi
else
  echo "FAIL webm muxer remux: ffmpeg failed"; fail=1
fi

exit "$fail"
