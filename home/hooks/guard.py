#!/usr/bin/env python3
"""PreToolUse(Bash): 되돌리기 어려운 명령은 실행 전에 사용자 확인(ask)으로 돌린다. 그 외는 관여하지 않는다."""
import json, re, sys

RULES = [
    (r"\bgit\s+push\b[^|;&]*(\s--force(?!-with-lease)\b|\s-f\b|\s\+\S)", "강제 push(히스토리 덮어쓰기)"),
    (r"\bgit\s+reset\s+--hard\b", "git reset --hard(미커밋 변경 삭제)"),
    (r"\bgit\s+clean\s+-[a-z]*f", "git clean -f(추적 안 된 파일 삭제)"),
    (r"\bgit\s+(filter-branch|filter-repo)\b", "히스토리 재작성"),
    (r"\brm\s+-[a-z]*r[a-z]*f?[a-z]*\s+(/|~|\$HOME|\*|\.)(\s|$)", "루트·홈·현재 디렉터리 전체 삭제"),
    (r"(?i)\b(drop\s+(table|database|schema|user)|truncate\s+table)\b", "DDL/전체 삭제 SQL"),
    (r"(?i)\bdelete\s+from\s+\w[\w.]*\s*(;|\"|'|$)", "WHERE 없는 DELETE"),
    (r"(?i)\bupdate\s+\w[\w.]*\s+set\b(?!.*\bwhere\b)", "WHERE 없는 UPDATE"),
]

def main():
    try:
        data = json.load(sys.stdin)
    except Exception:
        return
    cmd = (data.get("tool_input") or {}).get("command") or ""
    hits = [why for pat, why in RULES if re.search(pat, cmd)]
    if hits:
        print(json.dumps({"hookSpecificOutput": {
            "hookEventName": "PreToolUse",
            "permissionDecision": "ask",
            "permissionDecisionReason": "ASTRA guard: " + ", ".join(hits) + " — 사용자 확인 필요",
        }}, ensure_ascii=False))

if __name__ == "__main__":
    main()
