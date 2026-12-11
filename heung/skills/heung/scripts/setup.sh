#!/bin/bash
# /heung 환경 점검·준비. 스킬이 단계 시작 전에 자동으로 실행한다.
#   bash setup.sh            → 리서치용 점검 (채널 폴더·설정·ego-browser)
#   bash setup.sh media      → + 제작용 (Python 3.10+ 전용 환경, yt-dlp, ffmpeg, Pillow)
# 아무것도 지우지 않는다. 이미 준비된 것은 건너뛴다.
set -u
SKILL_DIR="$(cd "$(dirname "$0")/.." && pwd)"
CONF="$SKILL_DIR/config.local.env"
ok(){ echo "✅ $*"; }; warn(){ echo "⚠️  $*"; }; need(){ echo "❌ $*"; MISSING=1; }
MISSING=0

# 1) 개인 설정 (깃에 올리지 않는 파일)
if [ ! -f "$CONF" ]; then
  cp "$SKILL_DIR/config.example.env" "$CONF"
  warn "설정 파일을 새로 만들었어요: $CONF"
fi
# shellcheck disable=SC1090
source "$CONF"
HEUNG_ROOT="${HEUNG_ROOT:-}"
if [ -z "$HEUNG_ROOT" ]; then
  need "HEUNG_ROOT(채널 폴더)가 비어 있어요 → 사용자에게 폴더 위치를 묻고 $CONF 에 적는다"
else
  mkdir -p "$HEUNG_ROOT/research" && ok "채널 폴더: $HEUNG_ROOT"
  LAST=$(ls -d "$HEUNG_ROOT"/ep[0-9]* 2>/dev/null | sed 's#.*/ep\([0-9]*\).*#\1#' | sort -n | tail -1)
  echo "   마지막 에피소드: ep${LAST:-없음}"
fi

# 2) 브라우저 (리서치 필수)
if command -v ego-browser >/dev/null 2>&1; then
  ok "ego-browser: $(command -v ego-browser)"
else
  need "ego-browser 없음 → ego-browser 스킬의 references/install.md 안내대로 사용자 승인 후 설치. 쓰레드·X는 로그인 필요(handOff)."
fi

# 3) 제작용 도구 (media)
if [ "${1:-}" = "media" ]; then
  VENV="${HEUNG_VENV:-$HEUNG_ROOT/.venv}"
  PY=""
  for c in python3.15 python3.14 python3.13 python3.12 python3.11 python3.10 python3; do
    p=$(command -v $c 2>/dev/null) || continue
    if "$p" -c 'import sys; sys.exit(0 if sys.version_info >= (3,10) else 1)' 2>/dev/null; then PY="$p"; break; fi
  done
  if [ ! -x "$VENV/bin/python" ]; then
    if [ -z "$PY" ]; then
      need "Python 3.10+ 없음 → 사용자에게 python.org 설치를 요청 (관리자 비밀번호 필요)"
    else
      "$PY" -m venv "$VENV" && ok "전용 Python 환경 생성: $VENV"
    fi
  fi
  if [ -x "$VENV/bin/python" ]; then
    "$VENV/bin/python" -m pip install -q -U "yt-dlp[default]" certifi Pillow imageio-ffmpeg 2>&1 | grep -viE "notice|invalid distribution" || true
    FF=$("$VENV/bin/python" -c "import imageio_ffmpeg;print(imageio_ffmpeg.get_ffmpeg_exe())")
    ln -sf "$FF" "$VENV/bin/ffmpeg"
    ok "yt-dlp $("$VENV/bin/python" -m yt_dlp --version) · ffmpeg · Pillow 준비 ($VENV)"
  fi
  for f in Pretendard-Medium.otf Pretendard-ExtraBold.otf NotoSansKR-Regular.ttf; do
    if ls ~/Library/Fonts/$f /Library/Fonts/$f >/dev/null 2>&1; then ok "폰트 $f"; else warn "폰트 $f 없음 → 사용자에게 설치 요청 (Pretendard, Noto Sans KR 무료)"; fi
  done
  [ -d /Applications/CapCut.app ] && ok "CapCut 설치됨" || warn "CapCut 없음 (초안 조립 단계에서 필요)"
fi

[ $MISSING = 0 ] && echo "READY" || echo "NOT_READY"
