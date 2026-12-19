#!/usr/bin/env bash
# ASTRA claude-config 설치: ~/.claude 에 CLAUDE.md·rules·skills·hooks를 연결하고 settings.json에 훅·권한을 병합한다.
# 멱등. 기존 사용자 파일은 ~/.claude/backups/astra-<시각>/ 로 백업. 사용: ./install.sh [--copy]  (--copy: 심볼릭 링크 대신 복사, Windows용)
set -euo pipefail
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/home"
DST="${CLAUDE_HOME:-$HOME/.claude}"
MODE=link; [ "${1:-}" = "--copy" ] && MODE=copy
TS=$(date +%Y%m%d%H%M%S)
BAK="$DST/backups/astra-$TS"   # 백업은 skills·rules 밖에 둔다(중복 로딩 방지)
mkdir -p "$DST/rules" "$DST/skills" "$DST/hooks"

place() {  # place <src> <dst>
  local s=$1 d=$2
  if [ -L "$d" ]; then rm -f "$d"
  elif [ -e "$d" ]; then
    if [[ $(basename "$d") == astra* ]] || grep -qs ASTRA "$d" 2>/dev/null || [ -f "$d/.astra" ]; then rm -rf "$d"
    else mkdir -p "$BAK"; mv "$d" "$BAK/"; echo "backup: $BAK/$(basename "$d")"; fi
  fi
  if [ $MODE = link ]; then ln -s "$s" "$d"
  else cp -R "$s" "$d"; if [ -d "$d" ]; then touch "$d/.astra"; fi; fi
}

place "$SRC/CLAUDE.md" "$DST/CLAUDE.md"
place "$SRC/hooks" "$DST/hooks/astra"
for f in "$SRC"/rules/*.md; do place "$f" "$DST/rules/astra-$(basename "$f")"; done
for d in "$SRC"/skills/*/; do place "${d%/}" "$DST/skills/$(basename "$d")"; done

python3 - "$SRC/settings.json" "$DST/settings.json" "$BAK" <<'PY'
import json, os, shutil, sys
src, dst, bak = sys.argv[1:]
ours = json.load(open(src, encoding="utf-8"))
cur = {}
if os.path.exists(dst):
    os.makedirs(bak, exist_ok=True); shutil.copy(dst, os.path.join(bak, "settings.json"))
    cur = json.load(open(dst, encoding="utf-8"))
cur.setdefault("$schema", ours["$schema"])
allow = cur.setdefault("permissions", {}).setdefault("allow", [])
allow += [a for a in ours["permissions"]["allow"] if a not in allow]
hooks = cur.setdefault("hooks", {})
for ev, groups in ours["hooks"].items():
    keep = [g for g in hooks.get(ev, []) if not any("hooks/astra/" in h.get("command", "") for h in g.get("hooks", []))]
    hooks[ev] = keep + groups
json.dump(cur, open(dst, "w", encoding="utf-8"), ensure_ascii=False, indent=2)
PY
find "$DST/backups" -maxdepth 1 -name 'astra-*' -mtime +14 -exec rm -rf {} + 2>/dev/null || true
echo "ASTRA claude-config 설치 완료 ($MODE): $DST"
