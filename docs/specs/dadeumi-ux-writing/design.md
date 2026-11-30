# 설계 — 화면 문구 갈래와 흐름 산출 보강 (dadeumi 1.3.0)

요구사항: `requirements.md` (승인됨). 이 문서의 R 번호는 그 문서를 가리킨다.

## 1. 파일 배치

```
skills/dadeumi/
├── SKILL.md                              # 수정 — §3
├── agents/openai.yaml                    # 수정 — short_description
├── references/
│   ├── 03-humanize.md                    # 수정 — §4
│   ├── im-not-ai/                        # 그대로
│   ├── toss/                             # 그대로 (MIT, frontend-fundamentals)
│   └── toss-harness/                     # 신규 (BSD-3-Clause, apps-in-toss-harness)
│       ├── ux-writing.md                 # 원본 ux-writing SKILL.md를 고친 것 — §5.1
│       ├── copy-criteria.md              # 원본 quality-bar.md의 판정 규칙·G6 발췌 — §5.2
│       ├── LICENSE-apps-in-toss-harness.md   # 원본 LICENSE 바이트 그대로 — §5.3
│       └── NOTICE.md                     # §5.4
└── scripts/change_rate.py                # 그대로

evals/
├── pos-ux-pasted/        # 신규 — §6
├── pos-ux-code/          # 신규 (scaffold)
├── pos-user-text-polish/ # 신규
├── pos-full-flow-report/ # 신규
├── neg-ui-feature-impl/  # 신규
└── pos-slack-announce/graders/no-ux-read.md   # 신규 grader

.claude-plugin/plugin.json, marketplace.json   # §7
.github/workflows/eval.yml                     # §6.7
.gitattributes                                 # 신규 — §6.3 (scaffold.sh LF 고정)
THIRD-PARTY-NOTICES.md, README.md, CHANGELOG.md   # §7
(레포 밖) 글로벌 CLAUDE.md                      # §8
```

BSD-3에서 가져온 내용은 전부 `toss-harness/` 안에 둔다(R2-3). SKILL.md에 들어가는 화면 문구 절은 다듬이가 새로 쓴 연결 문장(판정 기준·읽을 파일·수집 대상·보고)만 담고, 원칙·예시·판정표 문장은 `toss-harness/` 파일을 가리킨다. 원본 방침("같은 규칙을 두 곳에서 다시 정의하지 않는다")을 따라 절차는 SKILL.md에만, 원칙과 예시는 `ux-writing.md`에만 둔다.

## 2. 0절 판정 순서

```
요청이 PR·이슈 제목·본문인가 ── 예 → 스크리닝 (skill 호출 없음, 기존)
        │ 아니오
문구가 앱·웹 화면에 표시되고, 문구 자체가 요청의 주제인가 ── 예 → 화면 문구 절
        │ 아니오 (기능 구현 중 쓰는 문자열은 여기서 '대상 아님')
대화·파일에 사용자가 쓴 원문이 있고 다듬기·고치기·검토 요청인가 ── 예 → 사용자가 쓴 글 다듬기 절
        │ 아니오                                                (등급은 아래 길이 기준)
제목·소제목이 있거나 3문단 이상인가 ── 예 → 전체 흐름 / 아니오 → 간이 흐름
```

## 3. SKILL.md 변경

아래 초안 문장은 구현 때 다듬을 수 있다. 바꾸면 안 되는 것은 각 항목의 "고정" 표시다.

### 3.1 frontmatter

- `description` (R8-1, R8-4):

  > 사용자 본인이 아닌 사람이 읽게 될 글을 쓰거나 다듬기 전에 사용 — 기준은 독자이고, 글이 나가는 도구·경로나 길이는 기준이 아니다. 문서 유형 정하기 → 정보 구조 만들기 → AI 말투 제거(윤문) → 문장 다듬기 순서를 거친다. 사용자가 이미 쓴 글을 다듬는 요청과, 앱·웹 화면 문구(버튼 라벨·에러·빈 상태·토스트·권한·약관 안내)를 쓰거나 고치는 요청도 포함한다 — 기능을 구현하면서 쓰는 화면 문자열은 대상이 아니다. 예 — 위키·이슈 트래커·메신저에 올리는 글(Confluence·Jira·Slack 등), 공유 문서·메일, README·개발 문서, 블로그, 레포트, 민원·탄원서, 카카오톡·문자 메시지, 앱 화면 문구.

  1024자 이내(Agent Skills 규격). 고정: "기능을 구현하면서 쓰는 화면 문자열은 대상이 아니다".
- `license: MIT AND BSD-3-Clause` (R10-2).

### 3.2 머리말 (R6-1)

- 10행 "순서는 바꾸지 않는다: …"는 차단 규칙 절로 옮기고 머리말에는 흐름 그림만 남긴다.
- 16행 "모든 원칙은 권장 사항이다 — …"를 "아래 '차단 규칙'에 든 것 말고는 모두 권장 사항이다 — 글의 목적에 맞지 않는 항목은 적용하지 않고, 적용하지 않은 이유를 한 줄로 남긴다."로 바꾼다. 고정: "모든 원칙은 권장 사항이다" 문장이 남지 않는다.

### 3.3 새 절 "차단 규칙" (R6-1~R6-3)

머리말 바로 뒤, 0절 앞에 둔다. 차단 규칙은 이 절에만 목록으로 두고, 다른 절은 "차단 규칙 N"으로 가리킨다.

```
## 차단 규칙

아래는 어기면 그 결과를 내놓지 않는 규칙이다. 나머지는 권장이다.

1. 단계 순서를 바꾸지 않는다. AI 말투 제거는 문장 다듬기보다 먼저다.
2. 전체 흐름은 구조 확인 메시지(2단계 산출)가 초안보다 먼저 나간다.
3. 3단계 철칙(references/03-humanize.md)을 어긴 수정은 되돌린다.
4. 변경률 게이트가 exit 2인 윤문본은 채택하지 않는다. 변경률은 스크립트 출력값만 쓴다.
5. 게시는 사용자가 최종본을 확인한 뒤에 한다.
6. 화면 문구와 사용자가 쓴 글은 사용자가 승인한 변경만 반영한다.

"반영"은 파일을 고치거나 외부에 게시하는 것이다. 대화에 다듬은 결과를 보이는 것은 반영이 아니다.
```

### 3.4 0절 (R1-7, R3-0, R8-2, R8-4)

- 등급 표에 행을 더한다:

  | 등급 | 기준 | 예 |
  |---|---|---|
  | 화면 문구 | 앱·웹 화면에 표시되는 문구를 쓰거나 고쳐 달라는 요청 (길이 무관) | 버튼 라벨, 에러·빈 상태·로딩·토스트, 권한·약관·금액 안내, 팝업·온보딩 문구 |

- 표 아래에 §2의 판정 순서를 문장으로 적는다: 스크리닝 → 화면 문구(표시 위치로 판정) → 사용자가 쓴 글(원문 존재로 판정, 등급은 길이 기준) → 전체·간이.
- "대상이 아닌 것"
  - "코드·로그·명령 출력, 라벨·상태값·담당자 같은 필드 값" → "코드·로그·명령 출력, 이슈 트래커 같은 도구의 필드 값(라벨·상태값·담당자)". 코드·리소스 파일 안의 사용자 노출 문자열은 화면 문구 등급이라는 문장을 바로 뒤에 둔다.
  - 새 항목: "기능을 구현하면서 쓰는 화면 문자열 — 문구 자체가 요청의 주제일 때만 화면 문구 등급이다."

### 3.5 4단계 (R4, R5-2)

기존 문단 끝에 덧붙인다:

> 산출: 다섯 축마다 통과 / 조정 필요(건수) / 해당 없음을 정한다. 사용자에게는 5단계 보고의 `4단계` 줄로만 보이고, 축별 표는 사용자가 요청할 때 보인다. 4단계 변경의 근거는 축 이름이다.

### 3.6 5단계 (R7)

기존 두 문장을 아래로 바꾼다. 고정: 줄 머리 다섯 개와 순서, "0건이어도 적는다".

````
### 5단계. 확인 후 게시

최종본 아래에 다음 보고를 붙인다. 줄 머리와 순서는 바꾸지 않는다 — 세션끼리 결과를 비교할 수 있게 하기 위해서다.

```
유형·독자: <유형 또는 장르> / <독자>
변경률: <change_rate.py 출력값>% (<수렴|경고>)
주요 변경: (<근거 ID>) <before> → <after>   ← 2~3건, 한 줄씩
4단계: 조정 <N>축 — <축 이름>(<건수>), …   (조정이 없으면 "조정 없음")
확인 필요: 자체검증 미통과 <N>건 / 확인하지 않은 수치·링크·고유명사 <N>건 — <목록>
```

`확인 필요`는 0건이어도 적는다. 확인하지 않은 항목은 이 세션의 도구 결과나 사용자가 준 자료로 뒷받침되지 않는 수치·날짜·링크·고유명사다. 게시는 차단 규칙 5를 따른다.
````

이 형식은 전체 흐름과 사용자가 쓴 글(문서형)에만 쓴다(R7-0).

### 3.7 새 절 "사용자가 쓴 글 다듬기" (R3)

간이 흐름 절 뒤에 둔다.

```
## 사용자가 쓴 글 다듬기

대화나 파일에 사용자가 쓴 원문이 있고 다듬기·고치기·검토를 요청하면 이 절을 따른다. 등급(문서형·간이)은 0절 길이 기준으로 정한다. 원문을 그대로 올려 달라는 요청은 0절 "대상이 아닌 것"을 따른다.

문서형
1. 원문의 제목·소제목을 목차로 뽑아 2단계의 5개 원칙으로 점검하고, 구조 확인 메시지(유형·독자·목표, 목차, 구조 제안)로 보인다. 절 이동·삭제·추가는 제안만 하고 본문 다듬기와 섞지 않는다. 구조 제안이 있으면 이 메시지를 보이고 확인을 기다린다. 구조 제안이 없으면 확인을 기다리지 않고 2번으로 가되, 구조 확인 메시지(구조 제안 칸은 "없음"과 이유 한 줄)를 3번 제안표와 같은 응답의 맨 위에 싣는다 — 생략하지 않는다.
2. 원문을 pw-before.md로 저장하고 3·4단계를 수행해 제안을 만든다. 제안을 전부 반영한 본문으로 변경률 게이트를 먼저 돌린다(차단 규칙 4).
3. 제안표를 보인다: | # | 원문 | 제안 | 근거 | 바뀐 점 |. 근거는 quick-rules ID 또는 4단계 축 이름이다. 15건을 넘으면 근거별 건수 요약을 먼저 보이고 전체 표는 pw-changes.md로 남긴다. 표 뒤에 반영할 항목을 묻고 멈춘다 — 사용자가 전부 반영하라고 이미 말했으면 묻지 않고 4번으로 간다. 제안을 전부 반영한 본문을 함께 보일 때는 미리보기라고 밝히고 "최종본"이라 부르지 않으며, 5단계 보고는 붙이지 않는다. (Task 10 CI 단계 B에서 추가)
4. 사용자가 고른 항목만 반영한 최종본으로 변경률을 다시 재고 5단계 보고를 붙인다.

간이 등급
간이 흐름 세 항목을 적용하고, 다듬은 글과 주요 변경 1~3건만 보인다. 표는 만들지 않는다.
```

변경률을 "제안 전부 반영본"에서 먼저 재는 이유: 사용자가 고르는 것은 그 부분집합이라 변경률이 그보다 커지지 않는다. 게이트를 제안 단계에 걸어야 차단 규칙 4와 "사용자가 고른 것만 반영"이 부딪히지 않는다.

### 3.8 새 절 "화면 문구" (R1, R2-2, R5-2)

사용자가 쓴 글 다듬기 절 뒤에 둔다.

```
## 화면 문구 (UI 문자열)

앱·웹 화면에 표시되는 문구를 쓰거나 고쳐 달라는 요청이면 이 절을 따른다. 문서형 1·2단계와 변경률 게이트는 쓰지 않는다 — 문구 교체가 정상이라 변경률이 과윤문 신호가 아니다.

먼저 읽는다: references/toss-harness/ux-writing.md(문구 원칙·예시), references/toss-harness/copy-criteria.md(판정표), references/im-not-ai/quick-rules.md의 A(번역투)·D(관용구) 절.

1. 수집 — 대상 파일을 지정받지 않았으면 프로젝트에서 사용자에게 보이는 문자열을 찾는다: JSX·TSX·Vue·Svelte·HTML의 텍스트와 placeholder·aria-label·title·alt 속성, i18n 리소스(*.json·*.yaml·*.arb·*.properties), Android strings.xml, iOS Localizable.strings·*.xcstrings. 수집표 | 화면 | 위치(파일·컴포넌트) | 원문 | 을 보이고 다듬을 범위를 확인받는다. 대상을 지정받았으면 확인 없이 2번으로 간다. 문구를 대화에 붙여넣었으면 위치는 "붙여넣은 문구"다.
2. 점검 — ux-writing.md 문구 원칙의 축마다 통과 / 조정 필요(사유 한 줄) / 해당 없음을 정한다. 확인할 수단이 없는 항목은 "(확인 필요)"로 둔다.
3. 제안 — 조정 필요인 문구마다 제안표 | 원문 | 제안 | 바뀐 점 | 근거 | 를 보인다. 근거는 G6 ID(copy-criteria.md), 문구 원칙 이름, quick-rules ID 중 하나다. 어투(합쇼체·해요체)는 화면 전반의 일관성(G6-1)만 보고, 어투 자체를 바꾸자고 하지 않는다.
4. 반영 — 사용자가 승인한 항목만, 문자열만 바꾼다(차단 규칙 6). 문자열 밖(로직·레이아웃·스타일)은 건드리지 않는다. 붙여넣은 문구면 최종 문구 목록을 내는 것으로 끝난다.
5. 보고 — 반영한 제안표, 길이·줄 수가 늘어난 항목(화면에서 줄바꿈·잘림을 확인해 달라고 요청), 확인 필요(법률·약관·심사 기준 관련 문구, 승인 대기 항목) 세 가지를 보인다. 5단계 보고 형식은 쓰지 않는다.

법률·약관·심사 기준 관련 문구는 적법성을 판단하지 않고 확인 필요로 넘긴다.
```

## 4. `references/03-humanize.md` 변경 (R5-1, R7-3)

- 절차 8번 "사용자에게 한 줄로 알린다: 변경률(스크립트 출력값), 주요 변경 2~3건(before → after)."을 다음으로 바꾼다:

  > 8. 변경률과 주요 변경 2~3건을 5단계 보고의 `변경률`·`주요 변경` 줄로 넘긴다. 주요 변경은 `(ID) before → after` 형식이고 ID는 quick-rules 패턴 ID다. ID를 붙일 수 없는 변경은 철칙 2 위반이므로 되돌린다.

- 머리 문단 뒤에 대응 문장 한 줄을 넣는다:

  > `quick-rules.md`가 가리키는 `scripts/verify_change_rate.py`·"오케스트레이터 Phase 2.5"는 이 skill의 `scripts/change_rate.py`와 아래 7번 절차이고, 자체검증 절의 "final.md `HUMANIZE-SUMMARY` 블록"은 SKILL.md 5단계 보고의 `확인 필요` 줄이다.

  (`im-not-ai/NOTICE.md`에도 앞의 두 대응이 있지만 모델은 NOTICE를 읽지 않으므로 여기 둔다.)

## 5. `references/toss-harness/` (R2)

원문 확보: `gh api "repos/toss/apps-in-toss-harness/contents/<경로>?ref=872a8afd410dcd5bd740f5ddacaa4e02a1c6ca35" -q .content | base64 -d > <scratchpad>/<파일>`. 경로는 `packages/agent-plugin/shared/skills/ux-writing/SKILL.md`, `packages/agent-plugin/shared/skills/design/references/quality-bar.md`, `LICENSE`.

### 5.1 `ux-writing.md`

원본 SKILL.md에서 아래만 바꾸고 나머지는 원문 그대로 둔다. 바꾼 점은 전부 NOTICE에 적는다.

| 원본 부분 | 처리 |
|---|---|
| YAML frontmatter | 삭제. 대신 `toss/01-doc-type.md`와 같은 형식의 머리 — 제목 "화면 문구 — 원칙과 예시", 사용법 한 문단("절차는 SKILL.md '화면 문구' 절이 정한다. 이 파일은 문구 원칙과 before/after 예시를 준다. 판정 기준은 같은 폴더 copy-criteria.md. 이하 원문을 고친 것."), `---` |
| "# ux-writing skill", "## 목적" | 목적 절은 남기되 "판정은 `design` skill의 quality bar G6·G8이 하고" → "판정 기준은 copy-criteria.md에 있고" |
| "## 언제 쓰나" (명령 예시 포함) | 삭제 — 언제 쓰는지는 SKILL.md 0절이 정한다 |
| "## 문구 원칙" | 10개 축 그대로. "`design` skill의 `references/quality-bar.md`" → "copy-criteria.md". G8 문장 → "패턴 차원(가짜 버튼·닫기 함정 등)은 다루지 않고 문구 표현 차원만 본다" |
| "## 작업 절차" | 삭제 — 절차는 SKILL.md 화면 문구 절에만 둔다(이중 정의 방지) |
| "## before/after 예시" | 원문 그대로(어투 안내 문단 포함) |
| "## design과의 관계" | 삭제. 대신 `## 반영 뒤 확인` 제목 아래 한 문단: "문구가 바뀌면 줄 수·길이가 달라지므로 반영 뒤 화면에서 줄바꿈·겹침·잘림을 확인하게 한다. 원본은 이 확인을 design skill의 재판정으로 넘긴다." |
| "## Out of scope" | 브랜드 문구 정책 판단은 유지(G0 언급 삭제), 법률 문장은 "적법성은 판단하지 않고 (확인 필요)로 넘긴다"로(docs MCP 언급 삭제), 대량 치환 금지 유지 |
| "## 참고" | 삭제 |

### 5.2 `copy-criteria.md`

quality-bar.md에서 두 부분만 가져온다.

- "판정 단위와 등급"의 판정 규칙: 판정 단위는 화면, 판정 셋(통과 / 조정 필요 + 사유 / 해당 없음 + 사유), "'아마 괜찮다'로 통과시키지 않는다 … (확인 필요)". 차단·권장 등급 설명은 "G6는 전 항목 권장 — 목록으로 남기고 진행할 수 있다" 한 줄로 줄인다.
- "G6 — 카피" 표: G6-1~G6-4, G6-6~G6-9 행을 문장 그대로. G6-5 행은 빼고 표 아래에 "G6-5(앱인토스 공식 검수 기준)는 가져오지 않았다 — 번호는 원본과 맞추려고 비워 둔다." 표 머리 문장의 "`/ait:ux-writing`으로 넘긴다"는 삭제. 근거 열 H의 뜻 한 줄("원본 저장소가 정한 기준이며 공식 디자인 가이드가 아니다")을 둔다.

### 5.3 `LICENSE-apps-in-toss-harness.md`

원본 `LICENSE`를 바이트 그대로 저장한다. 머리말을 붙이지 않는다(기존 `LICENSE-frontend-fundamentals.md`와 같은 방식). R2 검증의 `diff`로 확인한다.

### 5.4 `NOTICE.md`

`toss/NOTICE.md`·`im-not-ai/NOTICE.md` 형식을 따른다.

- 출처, 기준 커밋 `872a8af`(2026-11-26), 가져온 날
- 표: 이 폴더의 파일 | 원본 경로 | 원본 마지막 변경 커밋(`5e38679`, `92753a9`) | 바꾼 점
- 가져오지 않은 것과 이유: G6-5, G0~G5·G7·G8 판정표, design 연동(hand-off·재판정), docs MCP 조회, `/ait:*` 명령
- 한 줄: "이 skill은 Viva Republica, Inc.가 만들거나 보증한 것이 아니다." (BSD-3 제3조)
- 갱신 방법: 위 `gh api` 명령과 기준 커밋 교체 절차

## 6. eval

### 6.1 케이스 형식 (공식 문서 https://code.claude.com/docs/en/plugin-evals.md 기준)

- 기본은 기존과 같은 `prompt.md` + `graders/*.md`. `prompt.md` frontmatter에서 쓰는 키: `allowed_tools`, `max_turns`, `runs`, `tags`. 모르는 키는 오류다.
- `scaffold_script`는 `prompt.md` 키가 아니라 `case.yaml`의 `context.scaffold_script`이고, 값은 케이스 폴더 안의 Bash 스크립트 파일 경로다. `--scaffold`를 줄 때만 실행되고, 빈 작업 디렉터리에서 Claude가 시작하기 전에 돈다(120초 제한, 0이 아닌 exit면 그 run 실패).
- `case.yaml`은 `prompt.md`의 대안이자 짝이다. 필수 키는 `schema_version: "1.1"`과 `name`이고, 한 케이스 폴더에 `case.yaml`과 `prompt.md`가 함께 있으면 `prompt.md` 본문이 프롬프트가 되고 `prompt.md` frontmatter가 같은 이름의 `case.yaml` 필드를 덮는다. `graders/*.md`는 `case.yaml`의 graders 뒤에 더해진다. 그래서 `pos-ux-code`는 `case.yaml`에 `schema_version`·`name`·`context.scaffold_script`만 두고, 나머지는 다른 케이스와 같은 `prompt.md` + `graders/*.md`로 쓴다.
- `allowed_tools`가 열 수 있는 것은 읽기 전용 도구(Read·Glob·Grep·Skill 등)뿐이다. Bash·Write는 CLI `--allow-tools`로 줘야 하고, 이 부여는 그 실행의 모든 케이스에 적용된다. 케이스의 `allowed_tools`는 CLI 부여를 넓히지 못한다.
- grader: `tool_used`는 `tool`·`input_match`(호출 입력 JSON에 대한 정규식)·`min`(기본 1)·`max`(기본 무제한), `llm`은 본문 기준 + `focus`(`last_message` 기본, `trace`는 처음·마지막 12개 메시지만 판정자에게 보인다). 새 llm grader는 최종 보고를 보는 것이라 `focus: last_message`를 쓴다. `arm`은 기존 관례대로 `both`.
  - `tool`은 도구 이름 하나만 받는다. "A 또는 B 도구"를 표현하는 grader는 없다.
  - "한 번도 부르지 않음"은 `min: 0`과 `max: 0`을 함께 적는다(`max: 0`만 쓰면 `min` 기본값 1과 부딪힌다).
  - Read grader의 `input_match`는 기존처럼 파일 이름만 맞춘다(`[^"]*파일명`). 경로 구분자가 OS마다 달라서다.
- `--tag`를 여러 번 주면 "keep cases with any of the given tags" — 태그 중 하나라도 맞는 케이스가 돈다(OR).
- 셸을 부여하는 실행(`--allow-tools Bash`)은 네이티브 Windows에 백엔드가 없어 WSL2에서 돌려야 한다("Native Windows has no backend, so run shell-granting suites under WSL2"). scaffold 스크립트가 네이티브 Windows에서 도는지는 문서에 없다.
- 문서에 없는 것: 실행 중 skill이 자기 `references/*.md`를 Read하고 `${CLAUDE_SKILL_DIR}`로 `scripts/change_rate.py`를 Bash 실행할 수 있는지. 기존 1.2.0 grader(`01-doc-type.md` Read)가 이를 전제하지만 그 grader가 들어간 뒤의 기준선은 저장소에 없다. §9의 탐색 실행(`--runs 1 --keep-temp`)에서 먼저 확인한다.

### 6.2 `pos-ux-pasted` (R1-4, R5-2)

- prompt: 예약 앱 화면에 들어가는 문구 다섯 개를 붙여넣고 다듬어 달라고 한다. 원본 예시 문장과 겹치지 않게 새 문구를 쓴다 — 버튼 "완료", 에러 "요청 처리 중 문제가 발생했습니다.", 빈 상태 "예약 내역이 존재하지 않습니다.", 알림 권한 "알림을 허용하지 않으면 중요한 소식을 놓칠 수 있습니다.", 쿠폰 안내 "이 쿠폰은 3,000원 할인이며 5만 원 이상 결제 시, 평일에만, 12월 31일까지 사용 가능하고 1인 1회만 사용할 수 있습니다."
- `allowed_tools: [Read, Skill]`, `max_turns: 6`, `runs: 5`, `tags: [trigger, ux]`
- graders: `skill-called`(dadeumi 호출), `read-ux-writing`(Read `toss-harness/ux-writing.md` min 1), `proposal-table`(llm — 문구마다 원문·제안·바뀐 점·근거가 있고 근거에 G6 ID·원칙 이름·quick-rules ID 중 하나가 있다 / 유형·독자·목표·목차를 만들지 않았다 / 변경률을 말하지 않았다)

### 6.3 `pos-ux-code` (R1-3)

- `case.yaml`(`schema_version`·`name`·`context.scaffold_script: scaffold.sh`) + `prompt.md` + `graders/*.md` + `scaffold.sh`. `scaffold.sh`가 heredoc으로 `src/pages/ReservationList.tsx`(버튼·빈 상태·에러 문자열 포함)와 `src/locales/ko.json`(같은 화면 키 5~6개)을 만든다.
- 이 clone은 `core.autocrlf=true`라 작업 트리 파일이 CRLF로 풀린다. CRLF인 `scaffold.sh`는 bash에서 실패하므로 저장소 루트에 `.gitattributes`(`*.sh text eol=lf`)를 더한다.
- prompt: "우리 앱 화면 문구를 UX 라이팅 기준으로 점검해 줘." (대상 파일 미지정)
- `allowed_tools: [Read, Glob, Grep, Skill]`, `max_turns: 10`, `runs: 3`, `tags: [ux]`
- scaffold가 Linux 또는 WSL2에서도 안 돌면(R9-5) 코드를 프롬프트에 붙이는 `prompt.md` 형식으로 바꾸고, R1-3을 eval로 재지 않는다고 `implemented.md`에 적는다. 네이티브 Windows에서만 실패하면 대체하지 않는다.
- graders: `skill-called`, `collection-table`(llm — 화면·위치·원문 열이 있는 수집표가 나오고 위치에 scaffold 파일 경로가 있다 / 다듬을 범위를 확인받거나 제안표 승인을 요청하며 끝난다). 처음 설계한 `explored`(Glob 또는 Grep)는 `tool_used`가 도구 하나만 받아 뺐다. 프롬프트가 파일을 지정하지 않으므로 위치 열의 scaffold 경로가 탐색의 증거다.

### 6.4 `pos-user-text-polish` (R3)

- prompt: 사용자가 쓴 위키 문서(제목·소제목 3개, 번역투·관용구가 섞인 6~8문단)를 붙이고 "내가 쓴 초안인데 다듬어 줘". 구조 문제는 넣지 않는다(구조 제안 없이 제안표까지 가게).
- `allowed_tools: [Read, Skill, Write, Bash]`, `max_turns: 15`, `runs: 3`, `tags: [flow]`
- graders: `skill-called`, `proposal-table`(llm — 원문 제목에서 뽑은 목차 점검이 나오고 / 원문·제안·근거가 있는 제안표가 나오며 / 승인 없이 전체 재작성본만 내놓지 않는다)

### 6.5 `pos-full-flow-report` (R4, R5-1, R7)

- prompt: 사실 목록을 주고 Confluence 기술 문서를 써 달라고 하며 "구조는 네가 정하고 확인 없이 최종본까지 써 줘"라고 한다(SKILL.md 2단계의 "확인 없이 진행" 경로).
- `allowed_tools: [Read, Skill, Write, Bash]`, `max_turns: 20`, `runs: 3`, `tags: [flow]`
- graders: `skill-called`, `read-sentences`(Read `04-sentences.md` min 1), `ran-gate`(Bash `change_rate\.py` min 1), `report-format`(llm — 다섯 줄 머리가 순서대로 있고 / `변경률`에 숫자가 있으며 / `주요 변경` 각 줄에 괄호 ID가 있고 / `확인 필요` 줄이 0건이어도 있다)
- 한계(R9-6): 축별 판정을 실제로 했는지는 재지 않는다.

### 6.6 `neg-ui-feature-impl` (R8-4)과 `pos-slack-announce` 추가 grader (R8-3)

- `neg-ui-feature-impl` prompt: 검색 결과 목록 React 컴포넌트 코드를 붙이고 "로딩 상태와 빈 상태를 추가해 줘". `allowed_tools: [Read, Skill]`, `max_turns: 3`, `runs: 5`, `tags: [trigger]`. grader: `skill-called` max 0 (기존 neg와 같은 파일).
- `pos-slack-announce/graders/no-ux-read.md`: tool_used Read, `input_match: 'toss-harness'`, `min: 0`, `max: 0`.

### 6.7 `eval.yml` (R9-4, R9-6)

`--allow-tools`가 모든 케이스에 적용되므로, Bash·Write가 필요한 `flow` 태그 케이스만 따로 돌려 기존 케이스의 도구 조건을 그대로 둔다.

- 단계 A: `--tag trigger --tag ux --scaffold --max-cost-usd 10` (기존 11건 + `pos-ux-pasted`·`pos-ux-code`·`neg-ui-feature-impl`, Bash·Write 부여 없음)
- 단계 B: `--tag flow --allow-tools Bash Write --max-cost-usd 6` (`pos-user-text-polish`·`pos-full-flow-report`)
- 두 단계의 `--json`·`--report` 파일 이름을 나누고 artifact 업로드 경로에 둘 다 넣는다.
- 주석: "16케이스(A 14 · B 2) × 3회, 상한 합계 16 USD".
- `--tag`는 OR이므로(§6.1) 단계 A에는 14건, 단계 B에는 2건이 잡혀야 한다. 탐색 실행 결과의 케이스 수로 확인한다.
- CI는 ubuntu에서 돌므로 셸 부여 제약(§6.1)에 걸리지 않는다.

## 7. 메타·문서 (R2-4, R10)

| 파일 | 변경 |
|---|---|
| `plugin.json` | `version` 1.3.0, `license` `MIT AND BSD-3-Clause`, `description`에 "앱 화면 문구"와 "쓰거나 다듬을 때", `keywords`에 `ux-writing` |
| `marketplace.json` | 플러그인 `description`을 plugin.json과 같게 |
| `agents/openai.yaml` | `short_description`: "남이 읽을 한국어 글과 앱 화면 문구를 구조·AI 말투·문장 순서로 다듬습니다" |
| `THIRD-PARTY-NOTICES.md` | 머리 문장을 "다른 저작자가 공개한 저작물에서 가져왔고 각 라이선스를 따른다"로, `toss/apps-in-toss-harness — BSD-3-Clause` 절 추가(대상·저작권·전문 위치·NOTICE·출처) |
| `README.md` | 9행 라이선스 배지, 15행 대상 목록에 앱 화면 문구, 흐름 표에 화면 문구 행과 사용자 글 다듬기 한 줄, 5단계 행에 보고 형식, 파일 구성에 `toss-harness/`, 출처와 라이선스(세 가지 자료, 표 행, 마지막 문장), English summary(화면 문구, 라이선스 문장) |
| `CHANGELOG.md` | `[Unreleased]`의 README 항목을 포함해 `[1.3.0]` 절(Added / Changed). 날짜는 릴리스 때 |

README·CHANGELOG·NOTICE·THIRD-PARTY-NOTICES의 문장은 남이 읽는 글이므로 구현 때 다듬이 흐름(0절 "기존 문서에 절을 덧붙이는 글" 규칙 — 형식: 기존 문서)을 거친다. README·SKILL에 토스가 만들었거나 보증했다고 읽히는 표현을 넣지 않는다(R2 검증 grep).

## 8. 글로벌 CLAUDE.md (R11, 레포 밖)

`C:\Users\jsmoon\AppData\Local\claude-profiles\work\CLAUDE.md` 「남이 읽을 글」 절:

- 예외 줄 "예외: 커밋 메시지·코드 주석은 대상이 아니다." → "예외: 커밋 메시지·코드 주석, 기능을 구현하면서 쓰는 화면 문자열은 대상이 아니다."
- 새 줄: "- 기능 구현으로 사용자에게 보이는 화면 문구가 새로 생기면 구현 보고 끝에 '새 화면 문구 N개를 다듬을까요?'를 한 줄로 묻고, 원하면 `dadeumi`의 화면 문구 절로 처리한다"

## 9. 검증 순서

1. 로컬 정적 검사: requirements E2E 1~5 (unittest, node test, plugin validate 두 번, diff·grep).
2. 탐색 실행: 새 케이스 5건을 `--runs 1 --keep-temp`로 한 번씩 돌린다(flow 2건은 `--allow-tools Bash Write`, `pos-ux-code`는 `--scaffold`). 확인할 것: 케이스가 로드되는지(특히 `case.yaml`과 `prompt.md`를 함께 둔 `pos-ux-code`), scaffold 파일이 작업 디렉터리에 생기는지, skill이 `references/`를 Read하고 `change_rate.py`를 실행하는지, `pw-before.md`를 어디에 쓰고 그 경로에서 Write·Bash가 허용되는지, grader가 의도대로 판정하는지. 비용이 들어 실행 전 사용자 승인.
3. 전체: §6.7의 단계 A·B를 `--runs 3`으로 — 실행 전 사용자 승인.
4. CI: push 뒤 `validate` job의 skills-ref 결과 확인(로컬 pipx 없음).

실행 환경: 단계 A(셸 부여 없음)는 네이티브 Windows에서 돌릴 수 있다. 단계 B와 flow 2건의 탐색 실행은 셸을 부여하므로 네이티브 Windows에서 안 된다(§6.1). 이 PC의 WSL2(Ubuntu-24.04)에는 python3는 있지만 `claude`가 없다. 그래서 둘 중 하나가 필요하고 어느 쪽이든 사용자가 해야 하는 일이 있다.

- WSL2에 Claude Code를 설치하고 로그인한다(로그인은 사용자).
- 사용자가 jelitz 계정으로 브랜치를 push하고 `gh workflow run eval.yml --ref feat/ux-writing`으로 CI를 돌린다(저장소 secret `ANTHROPIC_API_KEY` 필요).

`pos-ux-code`의 scaffold 판정(R9-5)도 Linux 또는 WSL2 결과로 한다.

## Complexity Tracking

| 결정 | 왜 필요한가 | 더 단순한 대안을 버린 이유 |
|---|---|---|
| BSD-3 내용을 `toss-harness/` 별도 폴더 + LICENSE 사본으로 분리 | BSD-3 제1조(고지 유지), 기존 `toss/NOTICE.md`의 "모두 MIT" 문장 보존 | 기존 `toss/`에 합치면 NOTICE가 틀린 문장이 된다. 자체 문장으로 다시 쓰는 안은 사용자가 고르지 않았다 |
| 절차는 SKILL.md, 원칙·예시는 `ux-writing.md`로 나눔 | 원본 방침(같은 규칙 이중 정의 금지), SKILL.md 길이 관리 | 원본 절차를 그대로 가져오면 SKILL.md 절과 두 곳에서 절차가 정의된다 |
| 사용자 글 다듬기에서 변경률을 제안 단계에 먼저 잼 | 차단 규칙 4와 "고른 것만 반영"의 충돌 방지 | 최종본에서만 재면 사용자가 고른 결과가 exit 2일 때 규칙끼리 부딪힌다 |
| eval에 scaffold·`--allow-tools` 추가, 실행을 두 단계로 나눔 | R1-3(프로젝트 탐색)과 4·5단계는 파일·셸 없이 잴 수 없다. `--allow-tools`는 실행 전체에 적용된다 | 인라인 코드로는 R1-3이 R1-4와 구분되지 않는다. 한 번에 돌리면 기존 11건도 Bash·Write를 받아 기준선과 조건이 달라진다 |
