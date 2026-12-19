# HANDOFF · claude-config
updated: 2026-12-20 KST · by: claude-code

## 목표
- 모든 클라우드·로컬 Claude Code 세션이 이 저장소의 공통 엔진·스킬·훅을 자동으로 쓰게 한다.

## 현재 상태
- 완료: CLAUDE.md v2, rules/legacy, skills(handoff·write·research), hooks(session-context·guard), install.sh [확인됨: claude -p 종단 테스트]
- 완료: 공개 저장소 생성, 환경 설정 스크립트 교체(clone+install, 실패 시 내장 CLAUDE.md v2) [확인됨: 두 경로 로컬 테스트]
- 완료: push, 원격 clone → 설정 스크립트 실행 → 설치·훅·스킬·가드 종단 테스트 [확인됨]

- 완료: ASTRA GAME OS 어댑터(rules/game-os.md, hooks/game.sh, session-context 분기) — 게임 저장소 무변경 [확인됨: V21 head 083d0eb에서 intake BOUND·CI REVIEW, claude -p 훅·규칙 로딩]

## 다음 할 일
- [ ] 다음 새 클라우드 세션에서 `readlink ~/.claude/CLAUDE.md` 가 `~/.claude-config/...` 인지 확인(실제 컨테이너 빌드 검증)

## 차단·열린 문제
- 없음. 저장소는 공개여야 함(설정 스크립트는 비공개 저장소를 못 받음), 비밀값 넣지 말 것

## 결정
- 2026-12-19 · 공통 엔진(CLAUDE.md)과 전문 기능(skills·paths rules) 분리 · 상시 맥락 최소화
- 2026-12-19 · 상태 계승은 HANDOFF.md + SessionStart 훅 · 모델·도구 무관(ChatGPT도 읽음), 압축 후 자동 재주입
- 2026-12-19 · 서브에이전트·MCP·플러그인 추가 없음 · 기존 내장 기능으로 충분, 상시 비용 증가 방지

- 2026-12-20 · 게임 저장소에 CLAUDE.md/.claude 추가 안 함 · V21 intake SCOPE가 허용 경로 밖 파일을 막고, Claude Code가 AGENTS.md를 직접 읽음

## 참고
- 종단 테스트: 임시 저장소에서 `claude -p`로 훅 주입·스킬 목록·규칙 조건부 로딩·guard 차단 확인
