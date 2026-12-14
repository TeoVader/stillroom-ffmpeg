# Tests

`bash tests/smoke.sh <ffmpeg> [wrapper]` runs a built ffmpeg the way Stillroom's speech search does
(`-map 0:a:0 -vn -sn -dn -ac 1 -ar 16000 -f f32le pipe:1`, also with `-ss` before and `-t` after the input) on every
file in `fixtures/`, and checks the length of the raw float32 output. The `build` workflow runs it on the macOS binary
and, under Wine, on the Windows one.

The fixtures are 1 s of a 440 Hz sine (expected output: 64000 bytes), made with a full ffmpeg 8 (lavfi, libopus,
libmp3lame, libvorbis), not with this build:

| File | Container | Audio | Notes |
|---|---|---|---|
| `aac.mp4` | MP4 | AAC-LC 48 kHz stereo | 16×16 MPEG-4 video as the first stream |
| `pcm_s24le.mov` | QuickTime | PCM s24le 8 kHz stereo | 16×16 MPEG-4 video as the first stream |
| `alac.m4a` | MP4 | ALAC 8 kHz mono | |
| `ac3.mkv` | Matroska | AC-3 48 kHz | 16×16 MPEG-4 video as the first stream |
| `opus.webm` | WebM | Opus 48 kHz | libopus, remuxed from Ogg |
| `mp3.mp3` | MP3 | MP3 44.1 kHz | libmp3lame |
| `vorbis.ogg` | Ogg | Vorbis 44.1 kHz | libvorbis |
| `flac.flac` | FLAC | FLAC 22.05 kHz | |
| `s16le.wav` | WAV | PCM s16le 8 kHz | |
| `video-only.mp4` | MP4 | none | ffmpeg must report that there is no audio track |

Example (`pcm_s24le.mov`):

```sh
ffmpeg -f lavfi -i color=c=gray:s=16x16:r=10:d=1 -f lavfi -i sine=frequency=440:sample_rate=8000:duration=1 \
  -map 0:v -map 1:a -c:v mpeg4 -q:v 31 -c:a pcm_s24le -ac 2 pcm_s24le.mov
```
