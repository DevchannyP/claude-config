---
paths:
  - "os/v21/**"
---
# ASTRA GAME OS · Claude Code 어댑터 (공통 규칙은 저장소 AGENTS.md가 원본)
AGENTS.md(실행·재개 1~6, 재개 입력)를 그대로 따른다. 여기에는 ChatGPT의 GitHub 커넥터 동작을 Claude Code 도구로 바꾸는 방법만 둔다.
- 시작: `bash ~/.claude/hooks/astra/game.sh intake` 로 commits/trees/actions runs(REST)를 조립해 `session.mjs intake`를 실행한다. BOUND가 아니면 그 사유 범위만 보류한다.
  design은 MASTER-GDD, feedback은 state/feedback.json 값이다. Notion 03(ID: state/active.json `notion.feedback`)과 revision을 직접 대조하고, 다르면 `DESIGN=… FEEDBACK=…`로 다시 실행한다.
- 저장(AGENTS 5): 원격 후보 head = 로컬 HEAD를 확인한다. 산출물, current.json(seq+1, prior=HEAD), 새 `os/v21/NNNN.json`을 **한 커밋**으로 만든다. 파일 모드는 100644이고, 허용 경로 밖이나 `.claude/`, `CLAUDE.md`를 넣으면 intake가 SCOPE로 막는다.
  `git push origin HEAD:<후보 브랜치>`로 올리며 `--force`는 쓰지 않는다. 비강제 push가 CAS다. 거부되면 다른 실행자(ChatGPT)가 먼저 기록한 것이다. rebase·재시도하지 말고 fetch 후 새 current.json부터 다시 intake·계획한다.
- 저장 후(AGENTS 6): 같은 명령으로 새 head를 intake해 REVIEW/WAIT/REPAIR/HOLD를 판정한다. CI 대기는 독립 작업을 막지 않는다.
- 검증: `npm test`. Godot이 필요하면 `GODOT=$(bash ~/.claude/hooks/astra/game.sh godot) npm run verify:game`.
  클라우드 headless에서는 `scene`·`dungeon1~4`·`checkpoint_scene`이 더미 렌더러의 `ERROR: Parameter "m" is null`로 FAIL할 수 있다(2026-12-19 head 083d0eb 관측). 기능 PASS 문구와 분리해 기록하고 CI 결과로 판정한다.
- 실행자 표시: 커밋 trailer(Claude-Session)로 구분하고 기록 스키마는 바꾸지 않는다. 한 번에 한 실행자만 진행한다. 시작 시 원격이 앞서 있으면 그 기록부터 이어간다.
- HANDOFF.md를 만들지 않는다. 인계 원본은 current.json과 최신 NNNN.json이다. handoff 스킬을 요청받으면 이 둘을 요약해 준다.
- Notion: 읽기는 루트 '현재 운영'과 03. 쓰기는 04 DEVELOPMENT의 의미 있는 결과 링크만, 기존 규칙대로 한다. 상태 원본은 Notion이 아니라 브랜치다.
