---
allowed_tools: [Read, Skill, Write, Bash]
max_turns: 20
runs: 3
tags: [flow]
---

Confluence에 올릴 기술 문서를 써 줘. 주제는 상담 API의 호출 한도(rate limit) 설정이야. 독자는 다른 팀 백엔드 개발자고, 구조는 네가 정하고 확인 없이 최종본까지 써 줘.

사실:
1. API 게이트웨이는 Kong 3.4를 쓴다.
2. 호출 한도는 rate-limiting 플러그인으로 서비스마다 건다.
3. 기본값은 분당 600회이고, 상담 이력 조회 API만 분당 120회다.
4. 한도를 넘으면 게이트웨이가 HTTP 429와 Retry-After 헤더를 돌려준다.
5. 설정은 gateway-config 저장소의 kong.yaml에 있고, PR이 머지되면 deck sync로 반영된다.
6. 한도를 바꾸는 PR은 플랫폼팀 리뷰를 받아야 한다.
