# HANDOFF · claude-config
updated: 2026-12-19 KST · by: claude-code

## 목표
- 모든 클라우드·로컬 Claude Code 세션이 이 저장소의 공통 엔진·스킬·훅을 자동으로 쓰게 한다.

## 현재 상태
- 완료: CLAUDE.md v2, rules/legacy, skills(handoff·write·research), hooks(session-context·guard), install.sh [확인됨: claude -p 종단 테스트]
- 완료: 공개 저장소 생성, 환경 설정 스크립트 교체(clone+install, 실패 시 내장 CLAUDE.md v2) [확인됨: 두 경로 로컬 테스트]
- 차단: push 403 — Claude GitHub App이 이 저장소에 접근 권한 없음

## 다음 할 일
- [ ] App 권한 부여 후 `git push -u origin main`
- [ ] 새 클라우드 세션에서 `ls -la ~/.claude` 로 링크 설치·훅 동작 확인

## 차단·열린 문제
- 설정 스크립트는 비공개 저장소를 받을 수 없음 → 저장소는 공개여야 함(비밀값 없음)

## 결정
- 2026-12-19 · 공통 엔진(CLAUDE.md)과 전문 기능(skills·paths rules) 분리 · 상시 맥락 최소화
- 2026-12-19 · 상태 계승은 HANDOFF.md + SessionStart 훅 · 모델·도구 무관(ChatGPT도 읽음), 압축 후 자동 재주입
- 2026-12-19 · 서브에이전트·MCP·플러그인 추가 없음 · 기존 내장 기능으로 충분, 상시 비용 증가 방지

## 참고
- 종단 테스트: 임시 저장소에서 `claude -p`로 훅 주입·스킬 목록·규칙 조건부 로딩·guard 차단 확인
