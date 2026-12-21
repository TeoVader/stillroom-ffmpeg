# ffmpeg bundled with Stillroom: pinned sources and the exact build configuration.
# Read by build.sh (sourced) and by the release workflow (KEY=value lines only: keep one assignment per line,
# values in double quotes, no shell expansion inside them).
# LGPL only: never add --enable-gpl, --enable-nonfree, --enable-version3 or a GPL/nonfree library here.

FFMPEG_VERSION="8.1.4"
FFMPEG_URL="https://ffmpeg.org/releases/ffmpeg-8.1.4.tar.xz"
FFMPEG_SHA256="8155bdaf6640bfcec206d543a152832d1737a225eb64edf7d9e4f912f0f04bac"
# release tag of this build: raise it when anything below changes (the release tag, the app's notices and BUILD.txt show it)
BUILD_REV="stillroom5"

# AV1 decoder (BSD-2-Clause), linked statically
DAV1D_VERSION="1.5.5"
DAV1D_URL="https://downloads.videolan.org/pub/videolan/dav1d/1.5.5/dav1d-1.5.5.tar.xz"
DAV1D_SHA256="ca96b1d0ba3f01f55de7231d775892b64994ba061aaeeaaa4f662a390b3abf9e"

# build tools only (not shipped)
NASM_URL="https://www.nasm.us/pub/nasm/releasebuilds/3.01/nasm-3.01.tar.xz"
NASM_SHA256="b7324cbe86e767b65f26f467ed8b12ad80e124e3ccb89076855c98e43a9eddd4"
MESON_URL="https://github.com/mesonbuild/meson/releases/download/1.12.1/meson-1.12.1.tar.gz"
MESON_SHA256="ab0a6ca09f8ef70c564c8241fb5a23957886a0b53fb58412b5e07eaf07dba743"
LLVM_MINGW_URL="https://github.com/mstorsjo/llvm-mingw/releases/download/20261117/llvm-mingw-20261117-ucrt-ubuntu-22.04-x86_64.tar.xz"
LLVM_MINGW_SHA256="e7a15a49a2ea95e9f3d8a9d0cfabe5052a4b10fb4777cc54de5a8c27b64bb701"

# what the binary can read: camera and post-production formats Chromium does not decode, plus the usual ones in
# containers Chromium does not open (MXF). The copy made for the analysis has no sound; audio is decoded only to
# raw 16 kHz mono PCM for the on-device speech search (stillroom2: audio decoders, f32le/wav muxers, audio filters).
# Every audio decoder below is LGPL in ffmpeg (native decoders, no external library, nothing nonfree).
FF_DEMUXERS="mov,mxf,matroska,avi,mpegts,mpegps,wav,ogg,mp3,flac,aac"
FF_DECODERS="prores,dnxhd,cfhd,h264,hevc,libdav1d,mpeg2video,mpeg4,mjpeg,dvvideo,vp8,vp9,v210,v410,r210,rawvideo,qtrle,png,jpeg2000,aac,aac_latm,mp3,mp3float,mp2,mp2float,opus,vorbis,flac,alac,ac3,eac3,pcm_s16le,pcm_s16be,pcm_s24le,pcm_s24be,pcm_s32le,pcm_s32be,pcm_f32le,pcm_f32be,pcm_f64le,pcm_alaw,pcm_mulaw,adpcm_ima_qt"
FF_PARSERS="h264,hevc,av1,mpeg4video,mpegvideo,mjpeg,dnxhd,prores,vp8,vp9,png,jpeg2000,aac,aac_latm,mpegaudio,opus,vorbis,flac,ac3"
FF_FILTERS="scale,format,null,setsar,bwdif,aresample,aformat,anull,atrim"
FF_MUXERS="mp4,webm,null,pcm_f32le,wav,rawvideo"
# the raw float32 PCM of the speech search (`-f f32le`) and raw RGB24 frames of the YuNet hero selector (`-f rawvideo`)
FF_ENCODERS_AUDIO="pcm_f32le"
FF_ENCODERS_RAW="rawvideo"
FF_PROTOCOLS="file,pipe"
# encoders: only the system ones (patents licensed by Apple and Microsoft with the OS), never x264/x265
FF_ENCODERS_MAC="h264_videotoolbox,hevc_videotoolbox"
FF_HWACCELS_MAC="h264_videotoolbox,hevc_videotoolbox,prores_videotoolbox,mpeg2_videotoolbox,vp9_videotoolbox"
FF_ENCODERS_WIN="h264_mf,hevc_mf"
