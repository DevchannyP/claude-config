#!/usr/bin/env bash
# SessionStart(startup|resume|clear|compact): HANDOFF.md 핵심 구간과 git 상태를 짧게 맥락에 넣는다.
# 출력 상한 ~60줄. HANDOFF.md가 없으면 아무것도 넣지 않는다. 실패해도 세션을 막지 않는다.
cat >/dev/null 2>&1 || true   # stdin(JSON) 소비
root=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
f="$root/HANDOFF.md"
cfg="${ASTRA_CONFIG_DIR:-$HOME/.claude-config}"
# 설정 저장소를 백그라운드로 최신화(다음 세션부터 반영). 네트워크 실패는 무시.
[ -d "$cfg/.git" ] && (timeout 20 git -C "$cfg" pull -q --ff-only >/dev/null 2>&1 &) 
if [ ! -f "$f" ]; then  # HANDOFF.md 대신 자체 상태 원본을 쓰는 ASTRA GAME OS 저장소
  g=$(bash "$(dirname "$0")/game.sh" brief 2>/dev/null | head -n 12)
  [ -n "$g" ] && python3 -c 'import json,sys; print(json.dumps({"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":sys.argv[1]}}, ensure_ascii=False))' "$g"
  exit 0
fi
body=$(awk '
  /^## /{ keep = ($0 ~ /목표|현재 상태|상태|다음|차단|열린|Goal|Status|Next|Block/) }
  /^# |^updated:/{ print; next }
  keep { print }
' "$f" | head -n 50)
branch=$(git -C "$root" branch --show-current 2>/dev/null)
dirty=$(git -C "$root" status --porcelain 2>/dev/null | wc -l | tr -d ' ')
ctx="[HANDOFF.md 요약 · 전체는 $f] (branch: ${branch:-?}, 미커밋 파일: ${dirty:-0})
$body
→ 이어서 작업하기 전에 위 상태를 현재 코드와 대조한다. 끝낼 때 handoff 스킬로 갱신한다."
python3 -c 'import json,sys; print(json.dumps({"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":sys.argv[1]}}, ensure_ascii=False))' "$ctx"
