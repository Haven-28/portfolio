#!/bin/bash
# 이 저장소의 /heung 스킬을 Claude Code에 연결한다 (맥).
#   git clone <저장소> && cd heung-skill && bash install.sh [채널폴더]
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"; SRC="$HERE/skills/heung"; DST="$HOME/.claude/skills/heung"
mkdir -p "$HOME/.claude/skills"
if [ -L "$DST" ]; then rm "$DST"
elif [ -e "$DST" ]; then B="$HOME/.claude/skill-backups/heung-$(date +%Y%m%d%H%M%S)"; mkdir -p "$(dirname "$B")"; mv "$DST" "$B"; echo "기존 스킬을 백업했어요: $B"; fi
ln -s "$SRC" "$DST"; echo "연결 완료: $DST → $SRC"
[ -f "$SRC/config.local.env" ] || cp "$SRC/config.example.env" "$SRC/config.local.env"
if [ -n "${1:-}" ]; then sed -i '' "s#^HEUNG_ROOT=.*#HEUNG_ROOT=\"$1\"#" "$SRC/config.local.env"; fi
chmod +x "$SRC"/scripts/*.sh
bash "$SRC/scripts/setup.sh" || true
echo; echo "Claude Code에서 /heung 리서치 로 시작하세요. (빈 설정은 첫 실행 때 Claude가 물어봐요)"
