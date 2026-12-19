---
paths:
  - "**/*.java"
  - "**/*.jsp"
  - "**/*.xml"
  - "**/*.xrw"
  - "**/*.sql"
  - "**/*.properties"
---
# 레거시 Java·XML 작업 규칙
- 메서드명, SQL ID, 바인딩 키, XML 노드명, XRW instance 경로, JNDI 이름은 문자열로 서로를 참조해 컴파일러가 못 잡는다.
  바꾸기 전에 `rg -n '<이름>'`으로 Java·XML·JSP·XRW·SQL 전체 참조를 찾고 함께 고친다.
- 인코딩을 먼저 확인한다(`file -bi <파일>`). EUC-KR·CP949 파일은 그 인코딩으로 저장하고 UTF-8로 바꾸지 않는다. CRLF도 유지한다.
- MyBatis/iBATIS 매퍼를 바꾸면 해당 SQL ID를 쓰는 DAO·서비스 호출부와 파라미터 타입까지 확인한다.
