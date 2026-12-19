# claude-config (ASTRA)

Claude Code 개인 작업 환경. 공통 엔진은 항상 로드되고, 전문 기능은 필요할 때만 로드된다.

| 구성 | 로드 시점 | 역할 |
|---|---|---|
| `home/CLAUDE.md` | 항상 (~3.3KB) | 공통 원칙: 답변 형식, S/M/L 진행, 효율, 검증, 안전, 인계 |
| `home/rules/legacy.md` | `*.java *.jsp *.xml *.xrw *.sql *.properties` 를 읽을 때만 | 레거시 문자열 참조·인코딩 규칙 |
| `home/rules/game-os.md` | `os/v21/**` 를 읽을 때만 | ASTRA GAME OS 저장소: ChatGPT GitHub 커넥터 동작 → Claude Code(gh·git) 대응, 비강제 push CAS |
| `home/skills/handoff` | 설명만 상시, 본문은 호출 시 | HANDOFF.md 표준 형식, 재개, ChatGPT·Notion 연속성 |
| `home/skills/game-next` | 설명만 상시, 본문은 호출 시 | ASTRA GAME OS에서 "진행해/다음" → V21 한 스텝 선택·구현·검증·기록·push·재검증 |
| `home/skills/write` | 〃 | 집필·문서: 운영 문서 우선 → 개요 → 초안 → 검수 |
| `home/skills/research` | 〃 | 1차 출처·확인 수준 중심 조사 |
| `hooks/session-context.sh` | SessionStart (시작·재개·clear·압축 후) | HANDOFF.md 핵심 구간 + git 상태 주입, 이 저장소 백그라운드 pull |
| `hooks/game.sh` | 훅·수동 | `brief`(HANDOFF.md 없는 ASTRA GAME OS 저장소의 상태 요약), `intake`(재개 입력 조립·검증), `save`(상태·기록 생성·검증·한 커밋), `push`(비강제 CAS), `godot`(4.3 캐시 설치) |
| `hooks/guard.py` | Bash 실행 전 | 강제 push, reset --hard, clean -f, 루트/홈 rm -rf, DDL, WHERE 없는 UPDATE/DELETE → 사용자 확인 |

## 설치
클라우드 세션: 환경 설정 스크립트가 이 저장소를 `~/.claude-config`에 받아 `install.sh`를 실행한다(자동).

로컬 macOS·Linux:
```bash
git clone https://github.com/DevchannyP/claude-config ~/.claude-config && ~/.claude-config/install.sh
```
Windows(Git Bash): 심볼릭 링크 대신 복사. 갱신 후에는 다시 실행.
```bash
git clone https://github.com/DevchannyP/claude-config ~/.claude-config && ~/.claude-config/install.sh --copy
```
기존 `~/.claude` 파일은 `~/.claude/backups/astra-<시각>/`에 백업되고, `settings.json`은 덮어쓰지 않고 병합된다(재실행 안전).

## 수정
이 저장소에서 고치고 push한다. 링크 설치면 다음 세션 시작 시 자동 pull로 반영된다.
프로젝트별 규칙은 각 저장소의 `CLAUDE.md`·`.claude/rules/`에 두며 이 공통 원칙보다 우선한다.

## 제거
`~/.claude/{CLAUDE.md,rules/astra-*,skills/{handoff,write,research},hooks/astra}` 삭제, `settings.json`에서 `hooks/astra/` 항목 삭제.
