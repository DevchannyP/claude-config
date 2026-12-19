---
name: game-next
description: ASTRA GAME OS(AGENTS.md 첫 줄 "# ASTRA GAME OS") 저장소에서 "진행해", "다음", "계속", "다음 스텝", "이어서 개발"을 받으면 V21 다음 스텝 하나를 선택·구현·검증·기록·push·재검증까지 끝낸다. ChatGPT와 같은 후보 브랜치를 공유한다.
---
# game-next: "진행해" = V21 한 스텝 완주

원본 규칙은 저장소 AGENTS.md이고, 도구 대응은 rules/game-os.md에 있다. 이 스킬은 순서만 정한다. "진행해"는 이 스텝의 구현, 커밋, 후보 브랜치 비강제 push까지 승인한 것으로 본다. force push, main 쓰기, 보호 파일 수정, 헌법·승인 기획 변경, 외부 공개는 승인 범위에 들어가지 않는다.

## 1. 동기화 (2분 안에)
1. 후보 브랜치 체크아웃을 확인한다. 없으면 `git fetch origin "+refs/heads/<b>:refs/remotes/origin/<b>" && git switch -C <b> origin/<b>`를 실행한다. 원격이 앞서 있으면 `git pull --ff-only`를 실행한다(ChatGPT 기록 수용).
2. `bash ~/.claude/hooks/astra/game.sh intake`를 실행한다. HOLD면 사유만 보고하고 그 범위를 보류한다.
3. Notion 03(state/active.json `notion.feedback`)을 fetch한다. 최신 결정이나 revision이 current.json의 design/feedback과 다르면 그 피드백 반영이 이번 스텝이다.

## 2. 스텝 선택 (하나만, 아래 우선순위)
1. intake `ci.kind=REPAIR`: 직전 후보 CI 실패 로그(`gh run view <id> --log-failed`)를 재현하고 수정한다.
2. 미반영 Notion 피드백이나 사용자가 이번 메시지에서 지정한 목표.
3. `current.json.remaining`을 앞에서부터 본다. 자동 검증이 불가능한 항목(사람 플레이, 실기기, Steam, 게임패드, 목표 PC 성능)은 건너뛰고 "사용자 확인 필요"로만 보고한다. 첫 번째로 실행 가능한 항목을 고른다.
4. `node os/v21/session.mjs plan <goal>`의 reads를 최소 컨텍스트로 삼는다. 관련 GDD 절과 역할 원본만 추가로 읽는다.

선택 결과를 3줄로 적는다: 목표, 성공·실패 기준, 허용 변경 경로(`src|spikes/gb002|content|tests|data|os/v21|package.json|AGENTS.md`). 이 3줄을 적은 뒤 바로 구현한다(질문 없이).

## 3. 구현과 검증
- 실제 코드·콘텐츠·테스트를 작성한다. 새 동작에는 해당 테스트나 Godot 스모크 마커를 같이 추가한다.
- `npm test`를 반드시 실행한다. Godot이 관련되면 `GODOT=$(bash ~/.claude/hooks/astra/game.sh godot) npm run verify:game`을 실행하고, 출력된 `results.json` 경로를 기억한다.
- 실패하면 재현 → 원인 → 수정 → 영향받은 검증만 재실행한다. 같은 접근이 3번 실패하면 멈추고 미해결로 기록한다.
- headless 더미 렌더러 `ERROR: Parameter "m" is null`로 인한 FAIL은 기능 실패와 분리해 기록한다(CI로 판정).

## 4. 기록·저장 (한 커밋)
1. meta.json을 스크래치 경로에 쓴다: `{"title","scope","lesson","remaining":[갱신 목록],"environment":"<OS> Godot 4.3 headless Node <ver>","notionFeedback":{"page","observedLatestEdit","decision","repositoryRevision","scope"},"localChecks":"<results.json 경로 또는 {}>"}`. 필요하면 `phase`, `goal`, `completed`, `additionalEvidence`도 넣는다. 기능 증거 없이 completed를 올리지 않는다.
2. `bash ~/.claude/hooks/astra/game.sh save <meta.json>`: 출력·상태·기록을 만들고, 로컬 snapshot을 검증하고, 커밋한다. SCOPE나 MODE 오류가 나면 고친 뒤 다시 실행한다.
3. `git show --stat HEAD`로 자체 검토한다. 의도하지 않은 파일이나 비밀값이 있으면 `git reset --soft HEAD~1` 후 수정한다.
4. `bash ~/.claude/hooks/astra/game.sh push`를 실행한다. PUSH_REJECTED면 ChatGPT가 먼저 기록한 것이다. wip 브랜치에 보존하고, 새 head로 1단계부터 다시 시작해 겹치는지 판단한다.

## 5. 재검증과 보고
- push 후 `game.sh intake`를 실행한다. BOUND 여부와 CI(WAIT/REVIEW/REPAIR)를 확인한다. CI가 WAIT여도 끝낸다. 다음 "진행해"에서 1번 우선순위로 확인한다.
- Notion 04 DEVELOPMENT에는 의미 있는 결과(기능 단위 완료나 중요한 결정)만 링크한다.
- 보고는 5줄 이내로 한다: 스텝(seq·커밋), 바뀐 것, 검증(확인 수준), CI 상태, 다음 후보 1개. 전체 diff는 출력하지 않는다.
