# apps-in-toss-harness에서 가져온 파일

- 출처: https://github.com/toss/apps-in-toss-harness (BSD 3-Clause License — 같은 폴더의 `LICENSE-apps-in-toss-harness.md`)
- 기준 커밋: `872a8afd410dcd5bd740f5ddacaa4e02a1c6ca35` (2026-11-26), 가져온 날: 2026-11-30

이 skill은 Viva Republica, Inc.가 만들거나 보증한 것이 아니다.

## 고쳐서 가져온 파일

| 이 폴더의 파일 | 원본 경로 | 원본 마지막 변경 커밋 | 바꾼 점 |
|---|---|---|---|
| `ux-writing.md` | `packages/agent-plugin/shared/skills/ux-writing/SKILL.md` | `5e38679` | YAML frontmatter와 "# ux-writing skill" 제목을 빼고 사용법 머리(본문의 "절차"·"3단계"가 무엇에 해당하는지 포함)를 붙였다. "언제 쓰나"·"작업 절차"·"참고" 절을 뺐다 — 절차는 SKILL.md "화면 문구" 절이 정한다. "design과의 관계" 절은 "반영 뒤 확인" 한 문단으로 바꿨다. design skill과 quality-bar를 가리키는 문장은 `copy-criteria.md`를 가리키도록 고쳤다(목적 절 1곳, 문구 원칙 절 3곳). 문구 원칙의 G8 문장은 "패턴 차원은 다루지 않는다"로 바꿨고, Out of scope 절에서는 G0·docs MCP 언급을 빼고 법률 문구 항목을 "(확인 필요)로 넘긴다"로 고쳤다. "before/after 예시" 절은 원문 그대로다 |
| `copy-criteria.md` | `packages/agent-plugin/shared/skills/design/references/quality-bar.md` | `92753a9` | 제목과 사용법 머리를 새로 붙이고, "판정 단위와 등급" 절의 판정 규칙과 "G6 — 카피" 표만 가져왔다. 차단·권장 등급 설명은 "G6는 전 항목 권장" 한 줄로 줄였다. 표 머리의 `/ait:ux-writing` 문장을 빼고 근거 열 H의 뜻을 한 줄 붙였다. G6-5 행은 빼고 표 아래에 뺀 이유 한 줄을 붙였다 |

## 그대로 복사한 파일

| 이 폴더의 파일 | 원본 경로 |
|---|---|
| `LICENSE-apps-in-toss-harness.md` | `LICENSE` (바이트 단위로 같다) |

## 가져오지 않은 것과 이유

- G6-5(카테고리·검수 관련 문구와 검수 기준의 정합): 앱인토스 미니앱 검수에만 해당하고, 판정하려면 공식 문서 조회가 필요하다. 번호는 원본과 맞추려고 비워 뒀다.
- quality bar의 G0~G5·G7·G8 판정표: 화면 레이아웃·토큰·등록 자산·다크패턴 상호작용을 판정하는 항목이다. 다듬이는 문구만 다룬다.
- design skill 연동(G6 "조정 필요" hand-off, 반영 뒤 G6 재판정): 다듬이에는 design skill이 없다. 반영 뒤 화면에서 줄바꿈·잘림을 확인해 달라는 요청으로 대신한다.
- docs MCP 조회: 앱인토스 플러그인 안에서만 쓸 수 있다. 법률·검수 문구는 적법성을 판단하지 않고 확인 필요로 넘긴다.
- `/ait:*` 명령: 앱인토스 플러그인의 명령이다.

## 갱신 방법

```bash
R=<새 기준 커밋>
B="repos/toss/apps-in-toss-harness/contents"
gh api "$B/packages/agent-plugin/shared/skills/ux-writing/SKILL.md?ref=$R" -q .content | base64 -d > ux-writing-SKILL.md
gh api "$B/packages/agent-plugin/shared/skills/design/references/quality-bar.md?ref=$R" -q .content | base64 -d > quality-bar.md
gh api "$B/LICENSE?ref=$R" -q .content | base64 -d > skills/dadeumi/references/toss-harness/LICENSE-apps-in-toss-harness.md
```

받은 원본에 위 "바꾼 점"을 다시 적용해 `ux-writing.md`·`copy-criteria.md`를 고치고, 이 파일의 기준 커밋과 원본 마지막 변경 커밋을 바꾼다.
