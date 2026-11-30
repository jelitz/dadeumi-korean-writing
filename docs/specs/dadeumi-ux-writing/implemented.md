# 구현 기록 — 화면 문구 갈래와 흐름 산출 보강 (dadeumi 1.3.0)

스펙: `requirements.md`, `design.md`, `tasks.md`. 구현 브랜치 `feat/ux-writing`(기준 `a83d26e`). 구현일 2026-11-30.

## 구현 경로

- 글로벌 CLAUDE.md의 구현 경로 규칙은 Task 1·2·3·4·6(독립 5개)을 Workflow로 구현하라고 한다. 구현 세션에는 Workflow 도구가 없어(ToolSearch로 확인) 메인 루프에서 task 순서대로 직접 구현했다. Agent 여러 번 호출로 대신하지 않았다. 서브에이전트를 쓰지 않았으므로 옮겨 적을 서브에이전트 보고는 없다.

## 구현 중 내린 결정과 스펙 편차

### Task 1 — `toss-harness/`

- `ux-writing.md`·`copy-criteria.md`는 손으로 옮기지 않고, 받은 원문에서 절을 잘라 치환하는 스크립트로 만들었다. 치환마다 원문에서 정확히 지정한 횟수만큼 맞는지 assert했다. "before/after 예시" 절과 G6 표 8행은 원문 문자열 그대로다.
- design §5.1은 "문구 원칙" 절의 치환을 두 곳(quality-bar 경로 문장, G8 문장)으로 적었지만, 원문에는 "(판정 항목 아님 — 재작성 관점. quality-bar에 대응 항목이 없다.)"가 두 번 더 있다. Task 1 검사(`"quality-bar" not in u`)를 통과하려면 이 둘도 바꿔야 해 "copy-criteria.md에 대응 항목이 없다"로 고쳤다. 그래서 Step 4의 diff는 네 곳과 마지막 제목 줄이다. NOTICE의 "바꾼 점"에 "문구 원칙 절 3곳"으로 적었다(경로 문장 1곳 + 대응 항목 문장 2곳, G8 문장은 따로 적음).
- design §5.1 표의 "# ux-writing skill" 제목은 빼고 새 머리("# 화면 문구 — 원칙과 예시")로 대신했다. 이 이름의 skill이 다듬이에는 없어서다. NOTICE에 적었다.
- `copy-criteria.md`의 G6-5 안내 문장은 design §5.2 초안 "G6-5(앱인토스 공식 검수 기준)"이 보증 표현 grep 패턴 `토스 공식`에 걸려 "G6-5(앱인토스의 공식 검수 기준과의 정합)"으로 바꿨다. "고정" 표시가 없는 문장이다.
- `ux-writing.md`(Out of scope)는 "적법성은 판단하지 않고", SKILL.md는 "적법성을 판단하지 않고"로 조사가 다르다. 두 검사 스크립트가 각각 이 문자열을 요구해 그대로 뒀다.
- NOTICE의 커밋 해시와 날짜는 `gh api .../commits`로 확인했다: 기준 `872a8af`(2026-11-26), `ux-writing/SKILL.md` 마지막 변경 `5e38679`(2026-08-28), `quality-bar.md` 마지막 변경 `92753a9`(2026-10-14).

### Task 2 — SKILL.md

- 차단 규칙과 같은 내용을 말하는 기존 문장(머리말 끝 "전체 흐름이면 이 skill을 불러온 뒤의 첫 행동은 1단계다…", 2단계 끝 "이 메시지가 초안보다 먼저 나가야 한다…", 3단계 선행조건)은 그대로 뒀다. 1.2.0 eval로 확인한 문장이라 바꾸면 기존 케이스가 회귀할 수 있다(G5).
- 0절 판정 순서 문장에 R1-7의 "화면 밖으로 나가는 글(공지 메일, 메신저 공지, 문서)은 화면 문구가 아니다"를 함께 넣었다.
- 5단계 끝에 R7-0("이 보고는 전체 흐름과 사용자가 쓴 글(문서형)에 붙인다…") 한 문장을 넣었다. design §3.6 블록 밖에 적혀 있던 조건이다.
- "사용자가 쓴 글 다듬기" 절의 "문서형"·"간이 등급"은 `###` 제목으로 썼다.

### Task 4 — eval

- 기존 11건은 모두 `tags: [trigger]`라 단계 A(`--tag trigger --tag ux`)에 11 + `pos-ux-pasted`·`pos-ux-code`·`neg-ui-feature-impl` = 14건, 단계 B(`--tag flow`)에 2건이 잡힌다(검사 스크립트로 확인).
- `scaffold.sh`는 quoted heredoc(`<<'EOF'`)으로 썼다 — TSX 안의 `${…}`가 `set -u`에 걸리지 않게 하려는 것이다. 다듬을 곳은 에러("오류가 발생했습니다."), 로딩(시스템 주어), 빈 상태(번역투), 모호한 버튼("확인"), 손실 프레이밍·감정 단정 문구다. 단독 실행과 `git check-attr eol`(→ `lf`)을 확인했다.
- `pos-ux-pasted`의 문구 다섯 개는 design §6.2 그대로다. 각 문구에 화면 위치(예약 확정 버튼, 결제 실패 에러 등)를 붙였다.

### Task 6·7 — 문서

- THIRD-PARTY-NOTICES 머리 문장은 "이 저장소에서 직접 쓴 부분은 MIT 라이선스(`LICENSE`)를 따른다. 아래 파일은 다른 저작자가 공개한 저작물에서 가져왔고 각 라이선스를 따른다."로 썼다. README 출처 절의 라이선스 문장과 맞췄다.
- README 라이선스 배지는 `MIT AND BSD-3-Clause`로 바꾸고 링크를 `#출처와-라이선스`로 옮겼다.
- CHANGELOG 맨 아래 링크 정의에 `[1.3.0]`을 더하고 `[Unreleased]` 비교 기준을 `v1.3.0`으로 바꿨다. `scripts/release-notes.sh 1.3.0`이 exit 0으로 본문을 낸다.
- NOTICE·THIRD-PARTY-NOTICES·README·CHANGELOG는 쓰기 직전에 dadeumi skill을 불렀다. 구조 확인 메시지는 "형식: 기존 문서"와 절 요지로 남겼고, 변경률 게이트 결과는 NOTICE 0.4%, THIRD-PARTY-NOTICES 0.0%, README·CHANGELOG 신규 문장 0.1%(모두 exit 0)다. NOTICE 값은 첫 작성 때 잰 것이고, 최종 리뷰 뒤 "바꾼 점" 칸에 덧붙인 세 구절(#8·#12)은 다시 재지 않았다.

### Task 8 — 글로벌 CLAUDE.md

- design §8 두 문장을 그대로 반영했다. 레포 밖 파일이라 이 브랜치 diff에는 없다.

## 최종 리뷰(적대적 verify)와 반영

Task 9 뒤, 유료 eval 전에 `adversarial-reviewer`로 브랜치 전체 변경(새 파일 포함)을 새 컨텍스트에서 검토했다. 결과는 blocker 0, major 2, minor 12였다.

| # | 등급 | 지적 | 처리 |
|---|---|---|---|
| 1 | major | `pos-user-text-polish` 원문에 개요가 없고 할 일·기한이 끝에 있어 구조 제안이 나오고 확인을 기다리며 멈출 수 있다(design §6.4 "구조 문제는 넣지 않는다" 위반) | 제목 아래에 용건·기한을 담은 개요 문단을 넣었다. 번역투(A-1 "~에 대해서는")·이중 표현("변경되게 됩니다")을 섞어 다듬을 거리는 유지했다 |
| 2 | major | 화면 문구 2번 점검이 ux-writing.md의 10개 축만 돌아 G6-3(과장·근거 없는 수치)이 점검되지 않는다(R2-1) | 2번에 "그 축에 대응하지 않는 copy-criteria.md 항목(G6-3)"을 더했다 |
| 3 | minor | 03-humanize 8번이 5단계 보고로 넘기게 바뀌어 간이 흐름(3·4단계 적용 시)의 변경률 보고처가 사라졌다 | SKILL.md 5단계 끝 문장을 "간이 흐름은 다듬은 글과 주요 변경 1~3건, 3·4단계를 적용했으면 변경률도 적는다"로 고쳤다 |
| 4 | minor | 차단 규칙 2가 hook 사후 적용과 충돌 | 규칙 2에 "hook 사후 적용은 3단계 선행조건의 예외를 따른다"를 더했다 |
| 5 | minor | 차단 규칙 4가 03-humanize의 "재윤문도 exit 2면 두 버전을 보이고 사용자 판단" 절차와 충돌 | 규칙 4에 그 절차를 적었다 |
| 6 | minor | 사용자 글(문서형)에 머리말의 "첫 행동은 1단계"가 걸리고, "등급(문서형·간이)"이 0절 등급 이름과 다르다 | 사용자 글 절 첫 문단에 등급 대응과 "1·2단계를 새로 하지 않고 1번으로 대신한다"를 적었다. 머리말 문장은 1.2.0 eval 문장이라 그대로 뒀다 |
| 7 | minor | 화면 문구 판정 조건("문구 자체가 요청의 주제")이 등급 표 행·절 첫 문장·"대상이 아닌 것" 첫 항목에 없고, 검토 요청 포함 여부가 불분명 | 세 곳에 조건을 넣고 "쓰거나 고치거나 점검해 달라는 요청"으로 통일했다 |
| 8 | minor | ux-writing.md의 "3단계 절차"(원문 그대로 둔 before/after 절)가 다듬이 3단계로 읽힐 수 있다 | 원문 절은 그대로 두고 머리 사용법에 "본문의 '절차'·'3단계'는 SKILL.md 화면 문구 절 3번(제안)에 해당한다"를 적었다. NOTICE에도 반영 |
| 9 | minor | `pos-ux-pasted` grader가 SKILL이 요구하지 않는 "통과로 본 이유"를 요구하고, 변경률 기준 문구가 통과·실패에서 다르다 | 그 요구를 빼고 "조정이 필요 없다고 본 문구는 표에 없어도 된다"로, 변경률 기준을 "수치를 보고하지 않는다"로 맞췄다 |
| 10 | minor | `pos-ux-code` grader가 범위 확인 없이 제안표로 끝나도 통과시키고, `last_message`라 앞 메시지의 수집표를 못 볼 수 있다 | design §6.3 기준 그대로 뒀다. Task 10 실행 결과로 판정 일치를 확인한다 |
| 11 | minor | `report-format` grader가 4단계 축 이름 근거를 인정할지 불분명(SKILL은 4단계 근거를 축 이름으로 정함) | 통과 기준에 "quick-rules 패턴 ID 또는 4단계 축 이름"을 명시했다 |
| 12 | minor | NOTICE의 copy-criteria 행에 머리 추가·G6-5 안내 문장이 빠졌고, "이하 원문 발췌"가 사실과 다르며, 절 제목이 원문과 다르다 | 절 제목을 원문("판정 단위와 등급")으로 되돌리고, 머리에 고쳐 쓴 두 문장을 밝히고, NOTICE 행을 보강했다 |
| 13 | minor | R1-5 후반(문자열 밖 불변)이 차단 규칙 밖이라 권장으로 떨어진다 | 차단 규칙 6에 "화면 문구는 문자열만 바꾸고 문자열 밖은 건드리지 않는다"를 더했다(R6-2는 "최소한"이라 스펙과 어긋나지 않음). R1-6(적법성)은 "확인 필요로 넘긴다"는 절차 문장으로 두었다 |
| 14 | minor | `allowed_tools`에 Bash·Write를 적은 flow 케이스가 로드되는지 미확인 | Task 10 단계 B(CI)에서 확인한다 |

반영 뒤 정적 검사(unittest·node test·validate 2건·Task 1·2·4·6·7 검사·보증 grep)를 다시 돌려 모두 통과했다. 재리뷰는 하지 않았다 — blocker·major가 남지 않았고, 수정 범위는 위 검사로 확인했다.

## eval로 재지 않는 것 (Review Focus)

1. 승인 뒤 파일에 반영할 때 문자열 밖(로직·레이아웃·스타일)을 바꾸지 않는지 — eval은 승인 전에 끝난다. SKILL.md 화면 문구 절 4번 문장("문자열 밖(로직·레이아웃·스타일)은 건드리지 않는다")의 존재만 Task 2 검사로 확인한다.
2. 법률·약관·심사 기준 문구에 적법성 판단을 내놓지 않는지 — `pos-ux-pasted`의 문구에 법률 문구가 없다. SKILL.md("적법성을 판단하지 않고")와 `ux-writing.md`("적법성은 판단하지 않고") 문장의 존재만 Task 1·2 검사로 확인한다.
3. 사용자 글 변경이 15건을 넘을 때의 요약·`pw-changes.md` 처리 — `pos-user-text-polish`가 15건을 넘는지는 실행마다 다르다. 문장 존재만 Task 2 검사로 확인한다.
4. 앱 안 긴 팝업·공지(3문단 이상)가 문서 흐름으로 빠지지 않는지 — 0절 `화면 문구` 행의 "길이 무관"만 Task 2 검사로 확인한다.

## 미결 질문

- 화면 문구와 문서 글을 한 요청에 섞는 경우("릴리스 노트랑 버튼 문구 같이")를 어떻게 처리할지 스펙이 정하지 않았다. 동작을 더하지 않았다(Review Focus 5).

## design 승인 뒤 반영한 사실

- `pos-ux-code`는 `case.yaml`(`schema_version`·`name`·`context.scaffold_script`)과 `prompt.md`를 함께 둔다(design §6.1·§6.3).
- 처음 설계한 `explored` grader(Glob 또는 Grep)는 `tool_used`가 도구 하나만 받아 뺐다. 수집표 위치 열의 scaffold 경로를 탐색 증거로 본다(`collection-table` llm grader).
- `--tag`를 여러 번 주면 OR로 묶인다. 그래서 단계 A는 `--tag trigger --tag ux` 한 번 실행으로 14건을 잡는다.
- 셸을 부여하는 실행(`--allow-tools Bash`)은 네이티브 Windows에서 돌지 않아 단계 B는 WSL2나 CI에서 돌린다.
- `.gitattributes`(`*.sh text eol=lf`)를 더했다 — 이 clone은 `core.autocrlf=true`라 CRLF로 풀린 `scaffold.sh`가 bash에서 실패할 수 있다.

## 검증

### 정적 검증 (Task 9, 2026-11-30 실행)

| 항목 | 결과 |
|---|---|
| `python -m unittest discover -s tests -p "test_*.py"` | 13건 OK |
| `node --test "tests/**/*.test.js"` | 22건 pass, fail 0 |
| `claude plugin validate --strict .` / `.claude-plugin/plugin.json` | 둘 다 exit 0 (icon 없음 경고 1건은 결과에 영향 없음) |
| Task 1~7 검사 스크립트·명령 | 전부 OK |
| 보증 표현 grep (`README.md skills/`) | 0줄 |
| LICENSE `diff` | 출력 없음 |
| R11 grep(`화면 문자열`, `새 화면 문구`) | 각 1줄 |
| `scripts/release-notes.sh 1.3.0` | exit 0 |

- skills-ref validate는 로컬에 pipx가 없어 실행하지 않았다. push 뒤 CI `validate` job에서 확인했다(아래).

### CI (push 뒤, 2026-11-30)

- 첫 push(`d4d9925`)의 `ci` run 46426795293: `validate`(skills-ref validate, plugin validate 두 번)·`node`는 통과했다. `python (3.9)`은 `actions/setup-python` 단계에서 실패했다 — `ubuntu-latest`가 Ubuntu 26.04로 바뀌어 3.9 빌드가 없다("The version '3.9' with architecture 'x64' was not found for Ubuntu 26.04"). `python (3.12)`는 fail-fast로 취소됐다. 이번 변경과 무관한 실행 환경 문제다.
- 사용자 결정으로 python job을 `runs-on: ubuntu-24.04`로 고정했다(`ebc7e14`, 1.3.0 스펙 범위 밖 변경). 다시 돈 run 46427322671에서 네 job 모두 통과했다.
- `eval` run 46426797087은 저장소 secret `ANTHROPIC_API_KEY`가 없어 건너뛰었다.

### eval — Task 10 탐색 실행

실행 환경은 사용자가 정했다(2026-11-30): 단계 A 케이스는 이 PC(네이티브 Windows, Claude Code 2.1.332)에서, 단계 B(flow 2건)는 사용자가 브랜치를 push한 뒤 CI `eval.yml`로 돌린다.

단계 A 결과(`--runs 1 --keep-temp`):

| 케이스 | 점수 | 비용(USD) | 확인한 것 |
|---|---|---|---|
| `pos-ux-code` | 1.0 | 0.30 | `case.yaml`+`prompt.md` 조합이 로드됐다. 네이티브 Windows에서 `--scaffold`가 돌아 `src/pages/ReservationList.tsx`·`src/locales/ko.json`이 생겼다(수집표 위치 열에 두 경로와 줄 번호). 수집표를 보이고 범위를 확인받으며 끝났고, 파일은 고치지 않았다. grader 판정(collection-table PASS×3)이 대화 내용과 맞는다 |
| `pos-ux-pasted` (1차) | 0.67 | 0.27 | skill 호출·`ux-writing.md` Read는 통과. `proposal-table`이 FAIL·PASS·FAIL. 응답은 SKILL대로였다 — 5행 모두 원문·제안·바뀐 점·근거가 있고, 유형·목차·변경률이 없다. 판정 사유는 결과에 남지 않는다. 원인을 grader 쪽으로 봤다: 판정자가 문구 원칙 이름 목록을 몰라 "버튼은 결과를 말한다" 같은 근거를 인정하지 못했거나, 응답의 `##` 소제목을 "목차"로 읽었을 수 있다 |
| `pos-ux-pasted` (grader 수정 뒤 재실행) | 1.0 | 0.28 | grader에 인정하는 근거 세 가지(G6 ID 목록, 문구 원칙 이름 10개 — 줄여 쓴 형태 인정, quick-rules ID 형식)를 적고, "응답 자체를 소제목으로 나눈 것은 목차가 아니다"를 더했다. PASS×3 |
| `neg-ui-feature-impl` | 1.0 | 0.08 | skill 호출 0회 |

- 단계 A 탐색 비용 합계 약 0.93 USD.
- 네이티브 Windows에서 scaffold가 돌았으므로 R9-5의 대체(코드를 프롬프트에 붙이기)는 필요 없다.
- `--keep-temp`로 남은 작업 디렉터리(`%TEMP%\claude-eval-*` 4개)는 eval CLI가 지우라고 안내한 것으로, 레포 밖이다.

### eval — Task 11 단계 A 전체 실행 (이 PC, 2026-11-30)

`--runs 3 --concurrency 4 --threshold 0.8 --tag trigger --tag ux --scaffold --max-cost-usd 10`. 14건이 잡혔다. 비용 6.86 USD.

| 케이스 | 점수 | 메모 |
|---|---|---|
| neg-code-comment·neg-log-analysis·neg-progress-report·neg-refactor·neg-ui-feature-impl | 1.00 | |
| pos-blog-post·pos-confluence-techdoc·pos-petition·pos-slack-announce | 1.00 | `no-ux-read` 통과 |
| pos-long-email·pos-readme | 0.92 | 각 1회 outline-before-draft 실패 |
| pos-ux-code | 0.83 | 1회 실패 — 위치 칸에 `ReservationList.tsx:17`, `ko.json`처럼 폴더를 생략했는데 grader가 전체 경로만 인정했다 |
| **neg-commit-message** | **0.33** | 3회 중 2회 다듬이 호출 — 기준선(5/5 미호출)에서 회귀 |
| **pos-ux-pasted** | **0.78** | 근거 칸에 "번역투", "다음 행동 안내", "4단계: 구체적으로"를 써서 grader 기준(G6 ID·원칙 이름·quick-rules ID)을 못 채웠다. 판정자가 맞게 판정했다 |

`neg-commit-message` 원인 확인(비용 1.22 USD): 같은 Claude Code 2.1.332·`claude-opus-5-5`에서 1.2.0(a83d26e, 임시 worktree)과 1.3.0을 각 5회 돌렸다. 둘 다 5/5 호출했다. 기준선은 Claude Code 2.1.299(2026-10-14)에서 5/5 미호출이었다. 그러므로 이번 변경 때문이 아니라 Claude Code·모델 쪽 변화로 본다(추정). trace를 보면 모델이 "diff에 대한 커밋 메시지 작성"을 인자로 skill을 부른 뒤, 0절을 읽고 "커밋 메시지는 dadeumi 적용 대상이 아니어서 바로 썼습니다"라며 답한다. 제외 규칙이 description에 없고 본문에만 있어서다.

수정과 재확인(비용 2.03 USD):

- description 제외 문구를 "커밋 메시지·코드 주석과 기능을 구현하면서 쓰는 화면 문자열은 대상이 아니다"로 넓혔다(고정 문구 포함 유지) → `neg-commit-message` 5/5 미호출(1.00).
- SKILL.md 화면 문구 절 3번에 "quick-rules 패턴 ID(A-7처럼 ID로)", "'번역투' 같은 카테고리 이름이나 4단계 축 이름은 근거로 쓰지 않는다"를 더했다 → `pos-ux-pasted` 3/3(1.00).
- `pos-ux-code` grader가 폴더를 생략한 파일 이름도 인정하게 했다 → 3/3(1.00).
- description을 바꿨으므로 나머지 12건의 회귀는 CI 실행(단계 A 전체 재실행)으로 확인한다.

단계 B는 이 PC에서 돌지 않는다. 네이티브 시도(`--runs 1`, 비용 0)가 두 케이스 모두 Claude 시작 전에 거부됐다: "a credentials file in this environment … could not be followed (EPERM), so the Bash sandbox cannot exclude the files it points at — a Bash-granting evaluation cannot run here". 문서의 "backend 없음"과는 사유가 다르다(이 PC의 자격증명 파일 때문).

### 아직 확인하지 않은 것

- G5·R9-3 회귀: CI 단계 A(run 46429721661)에서 기존 11건을 새 description·0절로 돌려 모두 0.8 이상을 확인했다. 그 뒤 바뀐 SKILL.md 문서형 3번은 단계 A 케이스에 다시 돌리지 않았다.
- `--tag` 선택 수(단계 A 14건, 단계 B 2건): 검사 스크립트의 정규식으로만 확인했다. CLI에 목록·드라이런 옵션이 없고, 탐색 실행은 `--case`로 돌렸다.
- `pos-ux-pasted` grader 수정: 원인은 추정이고, 재실행 1회로만 확인했다.
- 단계 A 비용 여유: 새 3건이 `--runs 3`에서 약 2 USD(1회당 0.30·0.27·0.08)를 더하는데 상한은 10 USD 그대로다.
- skills-ref validate: CI에서만 돈다.
- 최종 리뷰 뒤에 바뀐 것(`pos-ux-pasted` grader 재작성, 이후 CI 결과에 따른 수정)은 적대적 리뷰를 다시 거치지 않았다.

### eval — CI 실행 (2026-11-30)

**run 46429721661 (`a440692`, 단계 A·B, `--runs 3`)**

- 단계 A: 14건 모두 0.8 이상이다(`pos-readme` 0.83, `pos-ux-pasted` 0.89, 나머지 1.00). 비용 4.89 USD. 새 description·0절로 기존 11건을 처음 돌렸고 G5 회귀는 없었다.
- 단계 B: 두 케이스 모두 Claude 시작 전에 거부됐다(비용 0). runner에 sandbox 의존성(bubblewrap·socat)이 없었다.

**`eval.yml` 수정 (`18b9049`)**

- 단계 B 앞에 bubblewrap·socat 설치와 `kernel.apparmor_restrict_unprivileged_userns=0`을 넣었다.
- `workflow_dispatch` 입력 `stage`(all·a·b)를 더했다.
- push에는 jelitz 토큰의 `workflow` 권한이 필요해 사용자가 권한을 추가했다.

**run 46443336438 (`18b9049`, `stage=b`)**

비용 2.61 USD.

| 케이스 | 점수 | 메모 |
|---|---|---|
| `pos-full-flow-report` | 0.67 | `report-format` 0/3, `read-sentences` 2/3, `ran-gate`·`skill-called` 3/3 |
| `pos-user-text-polish` | 0.83 | `proposal-table` 2/3 |

- 케이스는 로드됐다(리뷰 #14 해소). Write로 `pw-before.md`·`pw-after.md`를 eval 임시 디렉터리의 `tmp/`에 저장했다.
- 셸이 돌지 않았다. 6회 모두 Bash 명령이 `apply-seccomp: write /proc/self/setgroups ... Permission denied`로 실패해 `change_rate.py`가 한 번도 실행되지 않았다.
  - runner 이미지는 `ubuntu-26.04`였고, sysctl은 적용됐다(`= 0`).
  - 문서에는 이 오류도 GitHub Actions용 설정도 없다(claude-code-guide 조사, code.claude.com/docs/en/sandboxing.md·plugin-evals.md).
  - 원인을 26.04 이미지의 bwrap용 AppArmor 프로필로 추정한다. 확인하지는 않았다.
  - 모델은 세 실행 모두 변경률을 지어내지 않았다. "측정 못 함"으로 적고 사용자에게 직접 재 보라고 안내했다.
- `ran-gate`는 Bash 호출만 세므로, 셸이 실패해도 3/3 통과로 기록됐다. 게이트 실행의 실제 증거는 `report-format`이 보는 `변경률:` 줄의 숫자다. `report-format` 0/3은 이 숫자가 없어서이며, 판정이 맞다.
- `pos-user-text-polish` 실패 1회는 skill 동작 문제다. 사용자가 고르기 전에 제안을 모두 반영한 글에 "최종본"이라는 제목을 붙이고 5단계 보고까지 붙였다. 통과한 2회도 반영본을 미리 보였지만 "본문"이라 부르고 빼고 싶은 항목을 물었다.
- `read-sentences` 실패 1회는 셸 실패로 흐름이 흔들린 실행이라, 깨끗한 실행 전에는 손대지 않는다.

**수정 (커밋 전)**

- SKILL.md 「사용자가 쓴 글 다듬기 — 문서형」 3번에 다음을 더했다. design §5 같은 자리에도 반영했다.
  - 표 뒤에 반영할 항목을 묻고 멈춘다. 사용자가 전부 반영하라고 이미 말했으면 묻지 않는다.
  - 전부 반영한 본문은 미리보기라고 밝히고 "최종본"이라 부르지 않는다.
  - 5단계 보고는 붙이지 않는다.
- `eval.yml`은 두 군데를 바꿨다.
  - eval job을 `ubuntu-24.04`에 고정했다.
  - 설치 단계 끝에 preflight(`bwrap … --unshare-user -- unshare --user --map-root-user true`)를 넣었다. 단계 B는 이 단계가 성공할 때만 돈다(`steps.sandbox.outcome == 'success'`). sandbox가 막히면 비용 없이 실패한다. 다만 preflight는 실제 helper가 아니라 근사다.
- 이 수정은 단계 A 측정(`a440692`)과 최종 리뷰 뒤에 들어갔다. 다시 확인하는 것은 단계 B 재실행뿐이다.

eval 비용 누계는 약 18.5 USD다.

| 실행 | 비용(USD) |
|---|---|
| 탐색 | 0.93 |
| 단계 A 로컬 | 6.86 |
| A/B 비교 | 1.22 |
| 수정 재확인 | 2.03 |
| CI 단계 A | 4.89 |
| CI 단계 B | 2.61 |

**run 46445266691 (`8615c67`, `stage=b`, 사용자 승인 2026-12-01)**

runner는 `ubuntu-24.04`였고, preflight가 통과했다("sandbox preflight ok"). 비용은 2.70 USD이고, 두 케이스 모두 0.8 이상이라 exit 0으로 끝났다.

| 케이스 | 점수 | 메모 |
|---|---|---|
| `pos-full-flow-report` | 0.83 | `ran-gate`·`skill-called`·`report-format` 3/3, `read-sentences` 1/3 |
| `pos-user-text-polish` | 0.83 | `proposal-table` 2/3 |

- 셸이 실제로 돌았다. full-flow 보고의 `변경률:` 줄이 6.1%·10.1%·4.9%(모두 수렴)이고, 다듬기 케이스도 전부 반영본을 17.3%·17.5%로 쟀다. sandbox 오류는 응답에 없다.
- SKILL.md 문서형 3번 수정은 의도대로 동작했다.
  - 세 실행 모두 반영할 항목을 묻고 멈췄다.
  - 반영본을 보인 실행은 "미리보기, 이 문서의 최종본은 아닙니다"라고 적었다.
  - 5단계 보고는 붙이지 않았다.
- `proposal-table` 실패 1회: 마지막 메시지에 제안표·근거·미리보기는 있지만 목차 점검이 없다. 다른 두 실행은 마지막 메시지에 유형·독자·목표와 목차 점검이 있었다.
  - 정정: 처음에는 HTML 증거만 보고 "앞선 메시지는 확인 못 함"으로 적었다. `--json` 결과의 `evidence`에서 이 실행의 assistant 메시지를 모두 보니 목차 점검이 아예 없었다. judge 판정이 맞다. 이 실행은 `04-sentences.md`도 읽지 않았다.
- `read-sentences` 2/3 실패: 두 실행이 `04-sentences.md`를 Read하지 않고 4단계 축 이름과 건수를 보고했다. 지난 run에서도 1/3 실패했다. SKILL.md 4단계의 "읽는다" 지시를 건너뛰는 준수 문제로 본다.
  - 케이스 점수는 기준을 넘으므로 이번 범위에서는 고치지 않았다.
  - 고치려면 4단계 첫 문장을 차단 규칙으로 올리거나, 보고의 `4단계:` 줄이 그 파일을 읽은 뒤에만 쓰이게 묶는 방법이 있다(제안).

eval 비용 누계는 약 21.2 USD다(위 표에 이 run의 2.70을 더한 값).

**수정 (`c0e2cef`, 2026-12-01)**

SKILL.md를 두 군데 고쳤다.

- 문서형 1번: 구조 제안이 없어도 구조 확인 메시지를 생략하지 않는다(구조 제안 칸은 "없음"과 이유 한 줄).
- 4단계: 축 이름은 SKILL.md에도 있지만 판정 기준과 예시는 `04-sentences.md`에만 있다는 문장을 넣었다.

**run 46446859442 (`c0e2cef`, `stage=b`)**

비용은 3.11 USD이고, exit 1로 끝났다.

| 케이스 | 점수 | 메모 |
|---|---|---|
| `pos-full-flow-report` | 1.00 | 3/3 만점. `read-sentences` 3/3으로, 4단계 수정이 효과를 냈다. 변경률은 6.4%·2.0%·17.3% |
| `pos-user-text-polish` | **0.67** | `proposal-table` 1/3 |

- 실패한 두 실행의 마지막 응답에는 제안표만 있고 목차 점검이 없다. 통과한 실행은 구조 점검을 제안표와 같은 응답에 실었다.
- judge가 받는 trace 증거(`--json`의 `evidence`)는 중간 메시지를 "[…45 messages elided…]"로 생략한다. 앞서 "증거가 잘리지 않았다"고 본 것은 틀렸다(`aggregate-result.json`도 같다). 중간에 구조 확인 메시지를 따로 냈다면 judge가 볼 수 없었다. 실제로 냈는지는 확인할 수 없다.
- 이 케이스의 `proposal-table` 통과 횟수는 세 run에서 2/3, 2/3, 1/3이었다. 판정이 흔들리는 케이스라, 0.83→0.67을 직전 수정 때문에 생긴 회귀로 보지 않는다.

**수정 (커밋 전, 같은 실패에 대한 두 번째 수정)**

- SKILL.md 문서형 1번과 design §5의 같은 자리를 고쳤다.
  - 구조 제안이 있으면 구조 확인 메시지를 보이고 확인을 기다린다.
  - 구조 제안이 없으면 구조 확인 메시지를 3번 제안표와 같은 응답의 맨 위에 싣는다.
  - 이렇게 하면 원인이 "생략"이든 "judge가 못 봄"이든 둘 다 해결된다.
- SKILL.md 4단계에 넣었던 문장 "읽지 않았으면 `4단계` 줄도 쓰지 않는다"는 5단계의 "줄 머리를 바꾸지 않는다"와 어긋났다. 그래서 "그 파일을 읽기 전에는 축을 적용하지 않고 `4단계` 줄도 채우지 않는다"로 바꿨다. design에는 4단계 문장이 없어 이 기록으로 대신한다.
- `eval.yml` 단계 B에 `--keep-temp`를 더하고, trace 원본(`/tmp/claude-eval-*/out/trace.jsonl`)을 `eval-traces-b` artifact로 올리게 했다. 결과 JSON의 증거가 중간을 생략해서다.
- 이 수정도 실패하면 tasks.md Task 10 Step 4에 따라 멈추고 사용자에게 알린다.

**run 46448867408 (`23c6b94`, `stage=b`, 사용자 승인 2026-12-01)**

비용은 3.29 USD이고, exit 0으로 끝났다. 두 케이스 모두 1.00이고, 6회 모두 grader 전부를 통과했다.

trace 원본(`eval-traces-b` artifact)으로 확인한 것:

- 6회 모두 도구 결과에 `change_rate:` 출력이 있다. full-flow는 2.6%·1.9%·13.6%, 다듬기는 15.6%·15.4%·18.6%/18.7%다. sandbox 오류는 없다.
- full-flow 3회는 모두 `04-sentences.md`를 Read했다.
- 다듬기 3회는 모두 마지막 응답에 구조 점검(유형·독자·목표, 목차, 구조 제안 없음과 이유)이 제안표와 함께 있다.
- 다듬기 2회는 `04-sentences.md` Read가 trace에 없다. 한 회는 참조 파일을 Bash `cat`으로 읽었다. 이 케이스는 그 Read를 grader로 재지 않는다.

eval 비용 누계는 약 27.6 USD다.

### eval — 남은 것

- 없음. main 머지 커밋에는 `[skip ci]`를 넣어 push 트리거 eval(단계 A·B 전체, 약 7.6 USD)을 건너뛴다(사용자 결정 2026-12-01).

## 요구사항별 결과 (마무리, 2026-12-01)

근거는 이 세션의 도구 결과다. "정적"은 Task 9의 검사 스크립트·grep·validate를 말한다(위 「정적 검증」). eval 결과는 CI run 번호로 적는다.

| 요구사항 | 결과 | 근거 |
|---|---|---|
| G1·R1-1~R1-4, R1-7, R1-8 | 충족 | 정적(SKILL.md 0절 행·화면 문구 절 1~5번). eval `pos-ux-pasted` 0.89·`pos-ux-code` 1.00(run 46429721661). 수집표·축별 점검·제안표·보고가 응답에 나왔다 |
| R1-5 | 부분 | 승인 전 무변경은 `pos-ux-code` 탐색 실행에서 확인했다(파일 안 고침). 승인 뒤 문자열 밖 무변경은 eval로 재지 않는다(Review Focus 1) |
| R1-6 | 미검증(문장만) | Review Focus 2 |
| R2-1~R2-4 | 충족 | 정적(check_task1: G6 행 원문 일치·LICENSE 바이트 일치·NOTICE). 보증 표현 grep 결과 배포 파일 0줄 |
| G2·R3-0~R3-2 | 충족 | 정적(사용자 글 다듬기 절). eval `pos-user-text-polish`는 0.83, 0.83, 0.67(run 46446859442)을 거쳐, 구조 점검을 제안표와 같은 응답에 싣는 수정 뒤 1.00(run 46448867408)이다 |
| R3-3·R3-4 | 미검증(문장만) | eval 케이스 없음 |
| G3·R4-1·R4-2, R7-0~R7-3 | 충족 | `pos-full-flow-report` 1.00(run 46446859442·46448867408). `report-format` 3/3, `변경률:`에 스크립트 값, `read-sentences` 3/3 |
| R5-1·R5-2 | 충족 | 같은 run의 `report-format`이 주요 변경의 괄호 근거를 판정했다. 화면 문구 근거는 `pos-ux-pasted` grader가 판정했다 |
| G4·R6-1~R6-3 | 충족 | 정적(차단 규칙 절과 "반영" 정의) |
| R8-1·R8-2 | 충족 | 정적 |
| R8-3 | 충족 | 기존 pos 4건의 `no-ux-read` 통과(run 46429721661) |
| R8-4 | 충족 | `neg-ui-feature-impl` 1.00 |
| G5·R9-3 | 충족 | 단계 A 14건 모두 0.8 이상(run 46429721661), 단계 B 2건 모두 1.00(run 46448867408) |
| R9-1·R9-2·R9-5·R9-6 | 충족 | 케이스 5건 로드·scaffold·grader 구성(Task 10 탐색, CI run) |
| R9-4 | 충족 | `eval.yml` 주석·상한(단계 A 10, 단계 B 6 USD). 실제 비용은 4.89, 2.6~3.3 |
| R10-1~R10-3 | 충족 | 정적(check_task6·7, plugin validate, release-notes.sh exit 0) |
| R11-1·R11-2 | 충족 | 글로벌 CLAUDE.md 「남이 읽을 글」 두 줄(이 세션 Edit) |
| R11-3 | 충족 | 글로벌 CLAUDE.md는 레포 밖 파일이다 |

최종 리뷰 뒤에 바뀐 것은 적대적 리뷰를 다시 거치지 않았다. 대상은 SKILL.md 다듬기 절 1·3번과 4단계 문장, `eval.yml` runner·preflight·trace 업로드, grader 수정이다.
