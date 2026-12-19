#!/usr/bin/env bash
# ASTRA GAME OS 저장소용 Claude Code 어댑터(게임 저장소는 수정하지 않는다). AGENTS.md 첫 줄이 "# ASTRA GAME OS"인 저장소에서만 동작.
# 사용: game.sh brief            세션 시작 요약(session-context.sh가 호출, 읽기 전용)
#       game.sh intake           AGENTS.md '재개 입력'을 GitHub REST 응답으로 조립해 node os/v21/session.mjs intake 실행(읽기 전용)
#       game.sh godot            Godot 4.3 공식 바이너리를 ~/.cache/astra 에 받아 경로 출력(verify:game 용)
set -uo pipefail
root=$(git rev-parse --show-toplevel 2>/dev/null) || { echo "git 저장소 아님" >&2; exit 2; }
cd "$root"
head -1 AGENTS.md 2>/dev/null | grep -q '^# ASTRA GAME OS' || { [ "${1:-}" = brief ] && exit 0; echo "ASTRA GAME OS 저장소 아님" >&2; exit 2; }
cur=os/v21/current.json
repo=$(git remote get-url origin 2>/dev/null | sed -E 's#^.*github\.com[:/]##; s#\.git$##; s#^git/##')

case "${1:-brief}" in
brief)
  if [ ! -f "$cur" ]; then
    root_id=$(python3 -c 'import json;print(json.load(open("state/active.json"))["notion"]["root"])' 2>/dev/null)
    echo "[ASTRA GAME OS] 이 체크아웃(branch: $(git branch --show-current))에는 $cur 가 없다. 기본 브랜치의 AGENTS.md·state/는 이력일 수 있다."
    echo "→ 작업 전 Notion 게임 루트(${root_id:-state/active.json의 notion.root}) '현재 운영'에서 기준 브랜치를 확인하고 전환한다: git fetch origin <branch> && git switch <branch>"
    exit 0
  fi
  b=$(python3 -c 'import json;print(json.load(open("os/v21/current.json"))["branch"])')
  timeout 6 git fetch -q origin "+refs/heads/$b:refs/remotes/origin/$b" 2>/dev/null
  local_h=$(git rev-parse --short HEAD); remote_h=$(git rev-parse --short "origin/$b" 2>/dev/null || echo '?')
  rel="동일"; [ "$remote_h" = '?' ] && rel="원격 미확인(오프라인)"; if [ "$remote_h" != '?' ] && [ "$local_h" != "$remote_h" ]; then
    if git merge-base --is-ancestor HEAD "origin/$b" 2>/dev/null; then rel="원격이 앞섬(다른 실행자가 기록) → git pull --ff-only 후 시작"; else rel="분기됨 → 작업 중지, 원격 기록 우선 확인"; fi; fi
  python3 - "$cur" <<'PY'
import json,sys
s=json.load(open(sys.argv[1]))
print(f"[ASTRA GAME OS V{s.get('schema')}] branch {s['branch']} · goal {s['goal']} · seq {s['seq']} ({s['record']}) · phase {s['phase']} · productionAccepted {s['productionAccepted']}")
print(f"design {s['design']} · feedback {s['feedback']} · completed {','.join(s['completed']) or '-'} · blocked {','.join(s['blocked']) or '-'}")
for r in s.get('remaining',[])[:4]: print('- 남음:',r[:160])
PY
  echo "local HEAD $local_h · origin/$b $remote_h · $rel · 미커밋 $(git status --porcelain | wc -l | tr -d ' ')"
  echo "→ AGENTS.md 실행·재개 1~6을 따른다. 시작 검증: bash ~/.claude/hooks/astra/game.sh intake"
  ;;
intake)
  command -v gh >/dev/null && command -v node >/dev/null || { echo "gh·node 필요" >&2; exit 2; }
  b=$(python3 -c 'import json;print(json.load(open("os/v21/current.json"))["branch"])')
  head=$(gh api "repos/$repo/branches/$b" -q .commit.sha) || exit 3
  main=$(gh api "repos/$repo/branches/main" -q .commit.sha) || exit 3
  [ "$(git rev-parse HEAD)" = "$head" ] || { echo "작업 사본 HEAD($(git rev-parse --short HEAD)) ≠ 원격 $b($head). git fetch origin $b && git switch --detach $head 또는 pull --ff-only 후 재실행" >&2; exit 4; }
  [ -z "$(git status --porcelain --untracked-files=no)" ] || { echo "추적 파일에 미커밋 변경 있음: 깨끗한 작업 사본에서 실행" >&2; exit 4; }
  feedback=${FEEDBACK:-$(python3 -c 'import json;print(json.load(open("state/feedback.json"))["revision"])')}
  design=${DESIGN:-$(grep -o 'GB-DIR-MASTER-V[0-9]*-[0-9]*' docs/gdd/MASTER-GDD.md | sort -uV | tail -1)}
  echo "intake 입력: branch=$b head=${head:0:7} main=${main:0:7} design=$design(MASTER-GDD) feedback=$feedback(state/feedback.json) · Notion 03 대조는 별도" >&2
  tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
  gh api "repos/$repo/commits/$head" > "$tmp/commit.json" || exit 3
  tsha=$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1]))["commit"]["tree"]["sha"])' "$tmp/commit.json")
  gh api "repos/$repo/git/trees/$tsha?recursive=1" > "$tmp/tree.json" || exit 3
  gh api "repos/$repo/actions/runs?event=push&head_sha=$head&per_page=100" > "$tmp/runs.json" || exit 3
  python3 - "$tmp" "$b" "$head" "$main" "$design" "$feedback" <<'PY' | node os/v21/session.mjs intake
import json,sys
t,b,h,m,d,f=sys.argv[1:]
L=lambda n: json.load(open(f"{t}/{n}.json"))
print(json.dumps({"branch":b,"head":h,"main":m,"design":d,"feedback":f,"commit":L("commit"),"tree":L("tree"),"runs":L("runs")}))
PY
  ;;
godot)
  d="${XDG_CACHE_HOME:-$HOME/.cache}/astra/godot-4.3"; bin="$d/Godot_v4.3-stable_linux.x86_64"
  if [ ! -x "$bin" ]; then
    mkdir -p "$d" && curl -fsSL --retry 2 -o "$d/g.zip" https://github.com/godotengine/godot/releases/download/4.3-stable/Godot_v4.3-stable_linux.x86_64.zip \
      && unzip -qo "$d/g.zip" -d "$d" && rm -f "$d/g.zip" || { echo "Godot 다운로드 실패" >&2; exit 3; }
  fi
  echo "$bin"
  ;;
*) echo "사용: game.sh brief|intake|godot" >&2; exit 2 ;;
esac
