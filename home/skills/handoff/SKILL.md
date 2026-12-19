---
name: handoff
description: 세션 인계·재개: 프로젝트 루트 HANDOFF.md를 표준 형식으로 갱신하고 새 세션·ChatGPT·Notion에서 이어받게 한다. "인계", "이어서", "어디까지 했지", "ChatGPT로 넘겨", 여러 세션 작업을 마칠 때.
---
# handoff

HANDOFF.md는 사람·Claude·ChatGPT가 같이 읽는 단일 상태 파일이다. 짧게(80줄 이하), 사실만, 현재 시점 기준으로 쓴다.

## 형식
```markdown
# HANDOFF · <프로젝트명>
updated: YYYY-MM-DD HH:mm KST · by: claude-code | chatgpt | 사람이름 · branch: <브랜치> · commit: <short sha>
notion: <Notion 미러 URL, 없으면 생략>

## 목표
<완료 기준을 검증 가능한 문장 1~3줄>

## 현재 상태
- 완료: … [확인됨/추정/미검증]
- 진행 중: …

## 다음 할 일
- [ ] 가장 먼저 할 일 (파일·명령까지 구체적으로)

## 차단·열린 문제
- … (필요한 사람/권한/결정)

## 결정
- YYYY-MM-DD · 결정 · 근거 (최근 10개만, 오래된 것은 docs/handoff-log.md로 옮김)

## 참고
- 핵심 파일 경로, 재현 명령, 관련 PR·이슈 URL
```
SessionStart 훅은 `목표`·`현재 상태`·`다음 할 일`·`차단` 구간만 자동 주입하므로 이 제목을 바꾸지 않는다.

## 갱신(세션 종료 시)
1. `git status`·`git log --oneline -10`·이번 세션 변경으로 사실을 확인한다. 기억만으로 쓰지 않는다.
2. `현재 상태`·`다음 할 일`은 덮어쓰고, `결정`은 날짜를 붙여 추가한다. 끝난 할 일은 지운다.
3. 코드 변경과 같은 커밋에 넣는다. push는 사용자 요청·승인 또는 클라우드 세션 규칙에 따른다.

## 재개(세션 시작 시)
1. HANDOFF.md를 읽고 `updated` 이후 커밋(`git log --since`)과 대조해 어긋난 점을 먼저 말한다.
2. `notion:` 링크가 있으면 Notion 쪽 `updated`가 더 최신인지 확인한다(ChatGPT가 거기서 갱신했을 수 있음). 최신 쪽을 기준으로 병합한다.
3. `다음 할 일` 첫 항목부터 진행한다.

## ChatGPT·Notion 연속성
- ChatGPT로 넘길 때: HANDOFF.md 내용 + "작업 규칙: 확인 수준 표기, 결정은 날짜와 근거, 끝나면 이 형식으로 갱신본을 돌려줄 것"을
  붙여넣기용 코드 블록 하나로 준다. ChatGPT가 GitHub·Notion 커넥터로 직접 읽을 수 있으면 파일 URL만 준다.
- Notion 미러는 사용자가 원할 때만: 같은 본문으로 `<프로젝트명> · HANDOFF` 페이지를 만들거나 갱신한다(새 페이지는 비공개 초안).
  URL을 HANDOFF.md `notion:`에 적는다. 원본은 항상 저장소의 HANDOFF.md다.
- ChatGPT가 돌려준 갱신본을 받으면 사실 여부를 코드와 대조한 뒤 반영하고 `by: chatgpt`를 남긴다.
