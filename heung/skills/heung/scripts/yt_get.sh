#!/bin/bash
# 승인받은 공식 영상만 받는다:  bash yt_get.sh <저장폴더> <파일이름> <유튜브ID>
# (setup.sh media 를 먼저 실행해 전용 환경을 준비해 둔다)
set -eu
SKILL_DIR="$(cd "$(dirname "$0")/.." && pwd)"; source "$SKILL_DIR/config.local.env"
VENV="${HEUNG_VENV:-$HEUNG_ROOT/.venv}"; PY="$VENV/bin/python"
export SSL_CERT_FILE="$("$PY" -c 'import certifi;print(certifi.where())')"
mkdir -p "$1"; cd "$1"
"$PY" -m yt_dlp --ffmpeg-location "$VENV/bin" --no-playlist --no-warnings -q \
  -f "bv*[height<=1080][ext=mp4]+ba[ext=m4a]/b[ext=mp4]/b" --merge-output-format mp4 \
  -o "$2.%(ext)s" "https://www.youtube.com/watch?v=$3"
rm -f ./._* 2>/dev/null || true
ls -la "$2.mp4"
