# 구현 과제 — 화면 문구 갈래와 흐름 산출 보강 (dadeumi 1.3.0)

구현 경로: 글로벌 CLAUDE.md 「하네스 우선순위」 구현 경로 규칙

**목표:** 다듬이 하나로 화면 문구·사용자가 쓴 글·문서를 모두 처리하고, 4·5단계가 정해진 산출을 남기게 한다.

**구조:** BSD-3에서 가져온 원칙·판정표는 `references/toss-harness/`에 두고, 절차는 `SKILL.md`의 새 절 세 개(차단 규칙 / 사용자가 쓴 글 다듬기 / 화면 문구)에만 둔다. 검증은 문자열 검사(python·grep·diff)와 `claude plugin eval` 두 단계 실행이다.

**스펙:** `requirements.md`(R 번호), `design.md`(§ 번호). 문안은 design의 해당 절을 가리킨다 — 이 문서에 옮겨 적지 않는다. design 초안 문장은 다듬어도 되지만 "고정" 표시가 붙은 것은 그대로 둔다.

## 전역 제약

- 작업 위치: `C:\Users\jsmoon\tmp\dadeumi-korean-writing`, 브랜치 `feat/ux-writing`(기준 `a83d26e` = upstream main). managed 사본 `plugins\marketplaces\dadeumi`·`plugins\cache\dadeumi`는 고치지 않는다.
- 원문 기준 커밋 `872a8afd410dcd5bd740f5ddacaa4e02a1c6ca35`. 받는 명령: `gh api "repos/toss/apps-in-toss-harness/contents/<경로>?ref=872a8afd410dcd5bd740f5ddacaa4e02a1c6ca35" -q .content | base64 -d`.
- 버전 `1.3.0`, 라이선스 값 `MIT AND BSD-3-Clause`.
- 줄바꿈: 이 clone은 `core.autocrlf=true`라 작업 트리 파일이 CRLF다(`git ls-files --eol` → `i/lf w/crlf`). 검사는 python(`encoding="utf-8"`, `splitlines()`)으로 하고 grep에 `$` 앵커를 쓰지 않는다. 새로 만드는 `.sh`는 LF여야 한다(Task 4의 `.gitattributes`).
- 커밋하는 Python 코드와 검사 스크립트의 텍스트 I/O에는 `encoding="utf-8"`을 적는다.
- 남이 읽는 글(README·CHANGELOG·`toss-harness/NOTICE.md`·THIRD-PARTY-NOTICES)은 쓰기 직전에 `dadeumi` skill을 호출한다. design §7 표가 구조를 정했고 사용자가 승인했으므로, 구조 확인 메시지는 "형식: 기존 문서"와 절 요지 한 줄로 산출물 보고에 남기고 확인을 기다리지 않는다.
- README·`skills/`에 토스가 만들었거나 보증했다고 읽히는 표현을 넣지 않는다. 검사: `grep -rnE '토스 공식|토스가 만든|토스가 검증|토스 인증' README.md skills/` 0줄.
- `tasks.md`·`implemented.md`는 메인 루프만 고친다. 서브에이전트는 내린 결정·편차를 결과 보고에 적고, 메인 루프가 옮겨 적는다.
- 커밋 단계는 두지 않는다. 로컬 커밋 여부는 사용자가 정한다. push·PR은 사용자가 jelitz 계정으로 한다. `docs/specs/` 커밋 여부는 PR 때 정한다.
- `claude plugin eval` 실행은 비용이 들어 실행마다 사용자 승인을 받는다. 셸을 부여하는 실행(`--allow-tools Bash`)은 네이티브 Windows에서 안 돌아 WSL2나 CI에서 한다(design §9).

## 공유 인터페이스

여러 task가 같은 문자열을 쓴다. 여기 값만 쓴다.

| 항목 | 값 |
|---|---|
| 새 참조 폴더 | `skills/dadeumi/references/toss-harness/` |
| 그 폴더의 파일 | `ux-writing.md`, `copy-criteria.md`, `LICENSE-apps-in-toss-harness.md`, `NOTICE.md` |
| SKILL.md 새 절 제목 | `## 차단 규칙`, `## 사용자가 쓴 글 다듬기`, `## 화면 문구 (UI 문자열)` |
| 0절 새 등급 이름 | `화면 문구` |
| 차단 규칙 번호 | design §3.3의 1~6 순서. 다른 절은 "차단 규칙 N"으로 가리킨다 |
| 5단계 보고 줄 머리(순서 고정) | `유형·독자:` → `변경률:` → `주요 변경:` → `4단계:` → `확인 필요:` |
| description 고정 문구 | `기능을 구현하면서 쓰는 화면 문자열은 대상이 아니다` |
| 새 eval 케이스와 태그 | `pos-ux-pasted` [trigger, ux], `pos-ux-code` [ux], `neg-ui-feature-impl` [trigger], `pos-user-text-polish` [flow], `pos-full-flow-report` [flow] |
| eval 실행 단계 | A: `--tag trigger --tag ux --scaffold` (14건) / B: `--tag flow --allow-tools Bash Write` (2건) |

## Review Focus

스펙이 함의하지만 eval이 재지 않는 입력이다. 각 줄은 문자열 검사로 닫거나 `implemented.md`에 "eval로 재지 않음"으로 남긴다.

1. 승인 뒤 파일에 반영할 때 문자열 밖(로직·레이아웃·스타일)이 바뀐다 — eval은 승인 전에 끝난다. Task 2 검사에 "문자열 밖" 문장 존재를 넣고, Task 9에서 `implemented.md`에 기록한다.
2. 법률·약관·심사 기준 문구에 적법성 판단을 내놓는다 — `pos-ux-pasted`의 문구에는 법률 문구가 없다. Task 1·2 검사에 "적법성을 판단하지 않고" 문장 존재를 넣는다.
3. 사용자 글의 변경이 15건을 넘어 제안표가 대화를 덮는다 — Task 2 검사에 `pw-changes.md` 존재를 넣는다.
4. 앱 안 긴 팝업·공지(3문단 이상)가 길이 때문에 문서 흐름으로 빠진다 — Task 2 검사에 0절 `화면 문구` 행의 "길이 무관"을 넣는다.
5. 화면 문구와 문서 글을 한 요청에 섞는다("릴리스 노트랑 버튼 문구 같이") — 스펙이 정하지 않았다. 동작을 더하지 않고 Task 9에서 `implemented.md` 미결 질문으로 남긴다.

## 의존관계

```
Task 1 ─┐
Task 2 ─┤
Task 3 ─┼─→ Task 7 (README·CHANGELOG) ─┐
Task 4 ─┼─→ Task 5 (eval.yml) ─────────┼─→ Task 9 (정적 검증) → Task 10 (탐색 실행) → Task 11 (전체 실행)
Task 6 ─┘                              │
Task 8 (글로벌 CLAUDE.md, 메인 루프) ───┘
```

Task 1·2·3·4·6은 서로 독립이다(파일 소유가 겹치지 않는다). Task 5는 Task 4의 태그와 케이스 이름에, Task 7은 Task 1~6의 결과에 기댄다.

---

### ✅ Task 1: `toss-harness/` 참조 폴더 (R2-1~R2-3)

**Files:** Create `skills/dadeumi/references/toss-harness/{ux-writing.md, copy-criteria.md, LICENSE-apps-in-toss-harness.md, NOTICE.md}`

**Interfaces:** Produces 공유 인터페이스의 폴더·파일 이름, `ux-writing.md`의 "## 문구 원칙" 절(Task 2 화면 문구 절의 점검 축), `copy-criteria.md`의 G6 ID(G6-1~4, 6~9).

- [x] **Step 1: 원문 받기.** `SRC=<세션 scratchpad>/toss-src`를 만들고 전역 제약의 명령으로 세 파일을 받는다: `packages/agent-plugin/shared/skills/ux-writing/SKILL.md` → `$SRC/ux-writing-SKILL.md`, `packages/agent-plugin/shared/skills/design/references/quality-bar.md` → `$SRC/quality-bar.md`, `LICENSE` → `$SRC/LICENSE`. 기대: 세 파일 모두 비어 있지 않다.
- [x] **Step 2: 검사를 먼저 돌려 실패를 본다.** 아래 스크립트를 `$SRC/check_task1.py`로 저장하고 `python $SRC/check_task1.py $SRC` 실행. 기대: 파일이 없어 `FileNotFoundError`.

```python
import re, sys
from pathlib import Path
src = Path(sys.argv[1]); d = Path("skills/dadeumi/references/toss-harness")
u = (d / "ux-writing.md").read_text(encoding="utf-8")
c = (d / "copy-criteria.md").read_text(encoding="utf-8")
n = (d / "NOTICE.md").read_text(encoding="utf-8")
orig = (src / "ux-writing-SKILL.md").read_text(encoding="utf-8")
assert u.splitlines()[0] == "# 화면 문구 — 원칙과 예시"
heads = {l.strip() for l in u.splitlines() if l.startswith("## ")}
assert not heads & {"## 언제 쓰나", "## 작업 절차", "## 참고", "## design과의 관계"}, heads
for bad in ("quality-bar", "/ait:", "MCP", "G0"):
    assert bad not in u, bad
assert "/ait:" not in c
assert "copy-criteria.md" in u and "적법성은 판단하지 않고" in u
def section(t, h):
    m = re.search(rf"^{re.escape(h)}\s*$(.*?)(?=^## )", t, re.M | re.S)
    return m.group(1).strip()
assert section(u, "## before/after 예시") == section(orig, "## before/after 예시")
ids = [m.group(1) for l in c.splitlines() if (m := re.match(r"^\|\s*[*`]*(G6-\d)", l))]
assert ids == ["G6-1", "G6-2", "G6-3", "G6-4", "G6-6", "G6-7", "G6-8", "G6-9"], ids
assert "G6-5" in c
for s in ("872a8af", "5e38679", "92753a9", "Viva Republica, Inc.가 만들거나 보증한 것이 아니다"):
    assert s in n, s
print("task1 OK")
```

- [x] **Step 3: LICENSE.** `gh api "repos/toss/apps-in-toss-harness/contents/LICENSE?ref=872a8afd410dcd5bd740f5ddacaa4e02a1c6ca35" -q .content | base64 -d > skills/dadeumi/references/toss-harness/LICENSE-apps-in-toss-harness.md` — 파이프로 바로 써서 바이트를 보존한다. 머리말을 붙이지 않는다(design §5.3).
- [x] **Step 4: `ux-writing.md`.** `$SRC/ux-writing-SKILL.md`에서 design §5.1 표대로만 바꾼다. 머리 형식은 `references/toss/01-doc-type.md`를 따른다. "## design과의 관계"를 대신하는 문단은 `## 반영 뒤 확인` 제목 아래 둔다 — 제목이 없으면 "before/after 예시" 절에 붙어 Step 2의 절 비교가 깨진다. "## 문구 원칙" 절은 design §5.1의 두 치환 말고는 원문 그대로다 — `diff <(sed -n '/^## 문구 원칙/,/^## 작업 절차/p' $SRC/ux-writing-SKILL.md) <(sed -n '/^## 문구 원칙/,/^## before/p' <새 파일>)`의 차이가 그 두 문장과 마지막 제목 줄뿐인지 본다.
- [x] **Step 5: `copy-criteria.md`.** design §5.2대로 `$SRC/quality-bar.md`에서 판정 규칙과 G6 표 8행을 문장 그대로 옮긴다.
- [x] **Step 6: `NOTICE.md`.** `dadeumi` skill을 호출한 뒤 design §5.4 항목을 `references/toss/NOTICE.md` 형식으로 쓴다. 가져온 날은 작업한 날짜다. BSD-3 제3조 문장("이 skill은 Viva Republica, Inc.가 만들거나 보증한 것이 아니다.")은 윤문하지 않는다.
- [x] **Step 7: 검사 통과.** `python $SRC/check_task1.py $SRC` → `task1 OK`. 이어서 `gh api "repos/toss/apps-in-toss-harness/contents/LICENSE?ref=872a8afd410dcd5bd740f5ddacaa4e02a1c6ca35" -q .content | base64 -d | diff - skills/dadeumi/references/toss-harness/LICENSE-apps-in-toss-harness.md` → 출력 없음. 보증 표현 grep → 0줄.

### ✅ Task 2: `SKILL.md` (R1, R3, R4, R5-2, R6, R7-0~2, R8-1·2·4, R10-2)

**Files:** Modify `skills/dadeumi/SKILL.md` — 3행(description), 4행(license), 10행·16행(머리말), 18행 뒤(새 `## 차단 규칙`), 22~26행(등급 표), 28행 뒤(판정 순서), 32~37행(대상이 아닌 것), 79~81행(4단계), 83~85행(5단계), 100행 뒤 102행 앞(새 절 두 개).

**Interfaces:** Consumes Task 1의 파일 이름(경로 문자열만). Produces 공유 인터페이스의 절 제목·줄 머리·등급 이름·차단 규칙 번호.

- [x] **Step 1: 검사를 먼저 돌려 실패를 본다.** 아래를 `<scratchpad>/check_task2.py`로 저장하고 실행. 기대: 첫 assert에서 실패.

```python
import re
t = open("skills/dadeumi/SKILL.md", encoding="utf-8").read()
L = t.splitlines()
desc = re.search(r"^description: (.*)$", t, re.M).group(1)
assert len(desc) <= 1024, len(desc)
for s in ("기능을 구현하면서 쓰는 화면 문자열은 대상이 아니다", "앱 화면 문구", "다듬"):
    assert s in desc, s
assert "license: MIT AND BSD-3-Clause" in L
assert "모든 원칙은 권장 사항이다" not in t
idx = {}
for h in ("## 차단 규칙", "## 0. 대상과 등급 판정", "## 간이 흐름 (메시지형)",
          "## 사용자가 쓴 글 다듬기", "## 화면 문구 (UI 문자열)", "## (Claude Code 전용) 게시 도구가 hook에 막혔을 때"):
    assert L.count(h) == 1, h
    idx[h] = L.index(h)
v = list(idx.values())
assert v[0] < v[1] and v[2] < v[3] < v[4] < v[5], idx
block = L[idx["## 차단 규칙"]:idx["## 0. 대상과 등급 판정"]]
assert [l[:2] for l in block if re.match(r"^\d\. ", l)] == ["1.", "2.", "3.", "4.", "5.", "6."]
row = [l for l in L if l.startswith("| 화면 문구 |")]
assert len(row) == 1 and "길이 무관" in row[0]
assert "라벨·상태값·담당자 같은 필드 값" not in t and "이슈 트래커 같은 도구의 필드 값" in t
assert "기능을 구현하면서 쓰는 화면 문자열 — 문구 자체가 요청의 주제일 때만" in t
heads = ["유형·독자:", "변경률:", "주요 변경:", "4단계:", "확인 필요:"]
pos = [next(i for i, l in enumerate(L) if l.startswith(h)) for h in heads]
assert pos == sorted(pos) and all(sum(l.startswith(h) for l in L) == 1 for h in heads), pos
for s in ("0건이어도 적는다", "통과 / 조정 필요(건수) / 해당 없음", "반영이 아니다",
          "references/toss-harness/ux-writing.md", "references/toss-harness/copy-criteria.md",
          "pw-changes.md", "문자열 밖", "적법성을 판단하지 않고"):
    assert s in t, s
print("task2 OK")
```

- [x] **Step 2: frontmatter와 머리말.** design §3.1(description 초안, 1024자 이내, 고정 문구), §3.2(10행 문장 이동, 16행 문장 교체).
- [x] **Step 3: `## 차단 규칙` 절.** design §3.3 블록을 머리말 끝(18행) 뒤, `## 0. 대상과 등급 판정` 앞에 넣는다. 새로 쓰는 문장(§3.6~3.8)은 규칙을 다시 적지 않고 "차단 규칙 N"으로 가리킨다. 같은 규칙을 말하는 기존 문장(18·71·75행)은 그대로 둔다 — 1.2.0 eval로 확인한 문장이라 바꾸면 기존 케이스가 회귀할 수 있다(G5). 이 결정을 `implemented.md`에 적는다.
- [x] **Step 4: 0절.** design §3.4 — 등급 표 행, §2 판정 순서 문장, "대상이 아닌 것" 두 항목.
- [x] **Step 5: 4·5단계.** design §3.5 문단을 4단계 끝에 덧붙이고, 5단계를 design §3.6 블록으로 바꾼다. 줄 머리 다섯 개는 코드 블록 안에서 줄 첫머리에 둔다.
- [x] **Step 6: 새 절 두 개.** design §3.7(`## 사용자가 쓴 글 다듬기`)과 §3.8(`## 화면 문구 (UI 문자열)`)을 간이 흐름 절 끝(100행) 뒤, hook 절 앞에 이 순서로 넣는다.
- [x] **Step 7: 검사 통과.** `python <scratchpad>/check_task2.py` → `task2 OK`. `claude plugin validate --strict .` → exit 0. 보증 표현 grep → 0줄.

### ✅ Task 3: `references/03-humanize.md` (R5-1, R7-3)

**Files:** Modify `skills/dadeumi/references/03-humanize.md` — 3행 뒤(대응 문장), 48행(절차 8번).

**Interfaces:** Consumes 5단계 줄 머리 `변경률:`·`주요 변경:`·`확인 필요:`(이름만).

- [x] **Step 1: 검사 실패 확인.** `python -c "t=open('skills/dadeumi/references/03-humanize.md',encoding='utf-8').read(); assert '사용자에게 한 줄로 알린다' not in t; assert all(s in t for s in ('철칙 2 위반','HUMANIZE-SUMMARY','verify_change_rate.py','확인 필요')); print('task3 OK')"` → AssertionError.
- [x] **Step 2: 고친다.** design §4의 두 문장 — 8번 교체, 머리 문단 뒤 대응 문장.
- [x] **Step 3: 검사 통과.** 같은 명령 → `task3 OK`.

### ✅ Task 4: eval 케이스 5건, grader 1개, `.gitattributes` (R8-3, R8-4, R9-1, R9-2, R9-5, R9-6)

**Files:**
- Create `.gitattributes`: `*.sh text eol=lf`
- Create `evals/pos-ux-pasted/{prompt.md, graders/skill-called.md, graders/read-ux-writing.md, graders/proposal-table.md}`
- Create `evals/pos-ux-code/{case.yaml, prompt.md, scaffold.sh, graders/skill-called.md, graders/collection-table.md}`
- Create `evals/pos-user-text-polish/{prompt.md, graders/skill-called.md, graders/proposal-table.md}`
- Create `evals/pos-full-flow-report/{prompt.md, graders/skill-called.md, graders/read-sentences.md, graders/ran-gate.md, graders/report-format.md}`
- Create `evals/neg-ui-feature-impl/{prompt.md, graders/skill-called.md}`
- Create `evals/pos-slack-announce/graders/no-ux-read.md`

**Interfaces:** Produces 공유 인터페이스의 케이스 이름·태그(Task 5가 쓴다). Consumes Task 1의 파일 이름, 5단계 줄 머리.

grader 값(설계 §6.2~6.6):

| grader | frontmatter |
|---|---|
| pos의 `skill-called.md` | `evals/pos-readme/graders/skill-called.md` 그대로 |
| neg의 `skill-called.md` | `evals/neg-code-comment/graders/skill-called.md` 그대로(`min: 0`, `max: 0`) |
| `read-ux-writing.md` | `type: tool_used`, `tool: Read`, `input_match: '"file_path"\s*:\s*"[^"]*ux-writing\.md"'`, `min: 1` |
| `read-sentences.md` | 같은 형식, `[^"]*04-sentences\.md` |
| `ran-gate.md` | `type: tool_used`, `tool: Bash`, `input_match: 'change_rate\.py'`, `min: 1` |
| `no-ux-read.md` | `type: tool_used`, `tool: Read`, `input_match: 'toss-harness'`, `min: 0`, `max: 0` |
| llm grader 넷 | `type: llm`, `weight: 1`, `arm: both`, `focus`는 `pos-user-text-polish/proposal-table`만 `trace`(구조 확인과 제안표가 다른 메시지일 수 있다), 나머지 `last_message`. 본문은 `pos-readme/graders/outline-before-draft.md`처럼 "판정 대상 한 줄 / 통과: / 실패:"로, 기준은 design §6.2~6.5의 괄호 안 항목 |

- [x] **Step 1: 검사를 먼저 돌려 실패를 본다.** 아래를 `<scratchpad>/check_task4.py`로 저장하고 실행. 기대: 파일이 없어 실패.

```python
import re
from pathlib import Path
KEYS = {"schema_version", "name", "description", "tags", "plugins", "runs", "expected_outcome", "model",
        "max_turns", "timeout_seconds", "allowed_tools", "disallowed_tools", "append_system_prompt", "env"}
def fm(p):
    t = p.read_text(encoding="utf-8"); m = re.match(r"---\r?\n(.*?)\r?\n---", t, re.S); assert m, p
    return dict(l.split(":", 1) for l in m.group(1).splitlines() if ":" in l and not l.startswith(" "))
new = ["pos-ux-pasted", "pos-ux-code", "pos-user-text-polish", "pos-full-flow-report", "neg-ui-feature-impl"]
for c in new:
    d = Path("evals") / c
    assert set(fm(d / "prompt.md")) <= KEYS, c
    gs = list((d / "graders").glob("*.md")); assert gs, c
    for g in gs:
        assert fm(g)["type"].strip() in {"tool_used", "llm"}, g
assert fm(Path("evals/pos-slack-announce/graders/no-ux-read.md"))["min"].strip() == "0"
y = Path("evals/pos-ux-code/case.yaml").read_text(encoding="utf-8")
for s in ('schema_version: "1.1"', "name: pos-ux-code", "scaffold_script: scaffold.sh"):
    assert s in y, s
assert b"\r" not in Path("evals/pos-ux-code/scaffold.sh").read_bytes()
tags = {p.parent.name: fm(p).get("tags", "") for p in Path("evals").glob("*/prompt.md")}
a = [k for k, v in tags.items() if re.search(r"\b(trigger|ux)\b", v)]
b = [k for k, v in tags.items() if re.search(r"\bflow\b", v)]
assert len(a) == 14 and len(b) == 2 and not set(a) & set(b), (a, b)
print("task4 OK")
```

- [x] **Step 2: `.gitattributes`와 `pos-ux-code`.** `case.yaml`은 design §6.3 세 키만, 나머지 필드는 `prompt.md` frontmatter에 둔다. `scaffold.sh`는 `#!/usr/bin/env bash`, `set -euo pipefail`, heredoc 두 개로 `src/pages/ReservationList.tsx`(버튼·빈 상태·에러 문자열, 일부러 다듬을 곳 3개 이상)와 `src/locales/ko.json`(같은 화면 키 5~6개)을 만든다.
- [x] **Step 3: scaffold 단독 실행.** `REPO=$(pwd); T=$(mktemp -d); (cd "$T" && bash "$REPO/evals/pos-ux-code/scaffold.sh") && python -c "import json,sys; json.load(open(sys.argv[1],encoding='utf-8'))" "$T/src/locales/ko.json" && test -f "$T/src/pages/ReservationList.tsx" && echo scaffold OK` → `scaffold OK`. `git check-attr eol -- evals/pos-ux-code/scaffold.sh` → `eol: lf`.
- [x] **Step 4: 나머지 케이스.** design §6.2(문구 다섯 개는 그대로), §6.4(위키 초안 — quick-rules A·D 패턴이 섞인 6~8문단, 구조 문제 없음), §6.5(사실 목록 + "구조는 네가 정하고 확인 없이 최종본까지 써 줘"), §6.6(검색 결과 목록 React 컴포넌트 + "로딩 상태와 빈 상태를 추가해 줘"). 각 `prompt.md`의 `allowed_tools`·`max_turns`·`runs`·`tags`는 design 값 그대로.
- [x] **Step 5: 검사 통과.** `python <scratchpad>/check_task4.py` → `task4 OK`.

### ✅ Task 5: `eval.yml` 두 단계 (R9-4, R9-6)

**Files:** Modify `.github/workflows/eval.yml` — 3~4행(주석), 43~55행(실행 step), 57~64행(artifact).

**Interfaces:** Consumes Task 4의 태그.

- [x] **Step 1: 검사 실패 확인.** `python -c "t=open('.github/workflows/eval.yml',encoding='utf-8').read(); assert t.count('claude plugin eval .')==2; assert all(s in t for s in ('--tag trigger','--tag ux','--scaffold','--tag flow','--allow-tools Bash Write','--max-cost-usd 10','--max-cost-usd 6','ci-result-a.json','ci-result-b.json','ci-report-a.html','ci-report-b.html','16케이스(A 14 · B 2) × 3회, 상한 합계 16 USD')); print('task5 OK')"` → AssertionError.
- [x] **Step 2: 고친다.** 실행 step을 둘로 나눈다. 공통 옵션은 지금 그대로(`--trust-plugin --no-publish --ablation none --runs 3 --concurrency 4 --threshold 0.8`). 단계 A: `--tag trigger --tag ux --scaffold --max-cost-usd 10 --json evals/results/ci-result-a.json --report evals/results/ci-report-a.html`. 단계 B: `--tag flow --allow-tools Bash Write --max-cost-usd 6 --json evals/results/ci-result-b.json --report evals/results/ci-report-b.html`, 조건 `if: ${{ !cancelled() && steps.key.outputs.present == 'true' }}`(A가 실패해도 B 결과를 남긴다). artifact `path`에 네 파일. 머리 주석을 design §6.7 문장으로.
- [x] **Step 3: 검사 통과.** 같은 명령 → `task5 OK`.

### ✅ Task 6: 메타 파일과 THIRD-PARTY-NOTICES (R2-4 일부, R10-1, R10-2)

**Files:** Modify `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json`(13행), `skills/dadeumi/agents/openai.yaml`(3행), `THIRD-PARTY-NOTICES.md`(3행, 13행 절 뒤).

- [x] **Step 1: 검사 실패 확인.** 아래 명령 → AssertionError.

```bash
python - <<'EOF'
import json
p = json.load(open(".claude-plugin/plugin.json", encoding="utf-8"))
m = json.load(open(".claude-plugin/marketplace.json", encoding="utf-8"))
assert p["version"] == "1.3.0" and p["license"] == "MIT AND BSD-3-Clause" and "ux-writing" in p["keywords"]
assert "앱 화면 문구" in p["description"] and "다듬" in p["description"]
assert [x["description"] for x in m["plugins"] if x["name"] == "dadeumi"] == [p["description"]]
o = open("skills/dadeumi/agents/openai.yaml", encoding="utf-8").read()
assert 'short_description: "남이 읽을 한국어 글과 앱 화면 문구를 구조·AI 말투·문장 순서로 다듬습니다"' in o
n = open("THIRD-PARTY-NOTICES.md", encoding="utf-8").read()
assert "## toss/apps-in-toss-harness — BSD-3-Clause" in n and "다른 저작자가 MIT로 공개한" not in n
assert "skills/dadeumi/references/toss-harness/LICENSE-apps-in-toss-harness.md" in n
print("task6 OK")
EOF
```

- [x] **Step 2: 고친다.** design §7 표의 네 행. THIRD-PARTY-NOTICES는 `dadeumi` skill을 호출한 뒤 기존 두 절과 같은 다섯 항목(대상·저작권·전문 위치·NOTICE·출처)으로 쓴다. 저작권 줄은 원본 LICENSE의 줄을 그대로 옮긴다.
- [x] **Step 3: 검사 통과.** 같은 명령 → `task6 OK`. `claude plugin validate --strict .`와 `claude plugin validate --strict .claude-plugin/plugin.json` → 둘 다 exit 0.

### ✅ Task 7: README·CHANGELOG (R2-4, R10-3)

**Files:** Modify `README.md` — 9행(배지), 15행(대상 목록), 48행 `## 흐름` 절, 285행 `## 파일 구성`, 307~316행 `## 출처와 라이선스`, 320행 English summary. Modify `CHANGELOG.md` — `## [Unreleased]` 절.

**Interfaces:** Consumes Task 1~6의 결과(폴더·절 이름, 버전, 라이선스 값).

- [x] **Step 1: 검사 실패 확인.** 아래 명령 → AssertionError.

```bash
python - <<'EOF'
r = open("README.md", encoding="utf-8").read()
for s in ("BSD", "toss-harness", "apps-in-toss-harness", "화면 문구"):
    assert s in r, s
assert "이 저장소는 MIT 라이선스([LICENSE](LICENSE))를 따릅니다" not in r
assert "The whole repository is MIT licensed" not in r
c = open("CHANGELOG.md", encoding="utf-8").read()
assert "## [1.3.0]" in c
print("task7 OK")
EOF
```

- [x] **Step 2: 고친다.** `dadeumi` skill을 호출한 뒤 design §7의 README·CHANGELOG 행대로 쓴다. CHANGELOG는 `[Unreleased]`의 README 항목을 `## [1.3.0]` 절로 옮기고 Added / Changed로 나눈다. 날짜는 릴리스 때 붙인다(제목은 `## [1.3.0]`만).
- [x] **Step 3: 검사 통과.** 같은 명령 → `task7 OK`. `bash scripts/release-notes.sh 1.3.0` → exit 0, 본문 출력. 보증 표현 grep → 0줄.

### ✅ Task 8: 글로벌 CLAUDE.md (R11) — 메인 루프에서 직접

**Files:** Modify `C:\Users\jsmoon\AppData\Local\claude-profiles\work\CLAUDE.md` 「남이 읽을 글」 절(레포 밖).

- [x] **Step 1: 검사 실패 확인.** `grep -n "화면 문자열" <경로>`, `grep -n "새 화면 문구" <경로>` → 둘 다 0줄.
- [x] **Step 2: 고친다.** design §8의 두 문장(예외 줄 교체, 새 줄 추가).
- [x] **Step 3: 검사 통과.** 같은 두 명령 → 각 1줄 이상.

### ✅ Task 9: 정적 검증과 `implemented.md` (E2E 1~5)

**Depends:** Task 1~8.

- [x] **Step 1:** `python -m unittest discover -s tests -p "test_*.py" -v` → 전부 OK.
- [x] **Step 2:** `node --test "tests/**/*.test.js"` → 전부 pass.
- [x] **Step 3:** `claude plugin validate --strict .`, `claude plugin validate --strict .claude-plugin/plugin.json` → 둘 다 exit 0.
- [x] **Step 4:** Task 1~7 검사 스크립트·명령을 다시 모두 돌린다 → 전부 OK. 보증 표현 grep 0줄, LICENSE diff 출력 없음.
- [x] **Step 5:** `implemented.md`를 만든다: 구현 중 내린 결정(서브에이전트 보고에서 옮김), Review Focus 1·2(eval로 재지 않음), Review Focus 5(미결 질문), design 승인 뒤 반영한 사실(`case.yaml` 형식, `explored` grader 제외, `--tag` OR, 셸 부여 실행 환경, `.gitattributes`).
- [x] **Step 6:** skills-ref validate는 로컬에 pipx가 없어 CI `validate` job에서 확인한다고 `implemented.md`에 적는다.

### ✅ Task 10: 탐색 실행 (design §9-2) — 실행 전 사용자 승인

**Depends:** Task 9.

- [x] **Step 1: 실행 환경을 정한다.** (결정: 단계 A는 이 PC, 단계 B는 CI) 사용자에게 단계 B 환경을 묻는다: WSL2에 Claude Code 설치·로그인 / 브랜치 push 뒤 `gh workflow run eval.yml --ref feat/ux-writing`. 비용(케이스 5건 × 1회)과 함께 승인을 받는다.
- [x] **Step 2: 단계 A 케이스(네이티브 Windows).** `claude plugin eval . --trust-plugin --no-publish --ablation none --runs 1 --keep-temp --scaffold --case "pos-ux-*"`, `claude plugin eval . --trust-plugin --no-publish --ablation none --runs 1 --case neg-ui-feature-impl`. 확인: 케이스가 로드된다(`pos-ux-code`의 `case.yaml`+`prompt.md`), scaffold 파일이 작업 디렉터리에 생긴다, `toss-harness/ux-writing.md` Read가 기록된다, grader 판정이 대화 내용과 맞는다. scaffold가 네이티브 Windows에서만 실패하면 Step 3 환경에서 다시 본다(R9-5).
- [x] **Step 3: 단계 B 케이스(Step 1에서 정한 환경).** (CI run 46443336438·46445266691 — `implemented.md` 「eval — CI 실행」) WSL2면 `wsl -d Ubuntu-24.04 -- bash -lc 'cd /mnt/c/Users/jsmoon/tmp/dadeumi-korean-writing && claude plugin eval . --trust-plugin --no-publish --ablation none --runs 1 --keep-temp --tag flow --allow-tools Bash Write'`. 확인: `pw-before.md`를 어디에 쓰는가, 그 경로에서 Write·Bash가 허용되는가, `change_rate.py`가 `change_rate:` 줄을 내는가, `04-sentences.md` Read가 기록되는가.
- [x] **Step 4:** (grader가 아니라 SKILL.md 문서형 3번과 `eval.yml` runner·preflight를 고쳤다) grader가 대화 내용과 다르게 판정하면 grader(또는 프롬프트)를 고치고 그 케이스만 1회 다시 돌린다. 같은 수정이 두 번 실패하면 멈추고 사용자에게 알린다. 결과와 수정 내용을 `implemented.md`에 적는다.

### ⬜ Task 11: 전체 실행 (E2E 6) — 실행 전 사용자 승인

**Depends:** Task 10.

- [x] **Step 1:** (이 PC 1차 2건 미달 → 수정 → CI run 46429721661에서 14건 모두 0.8 이상) 단계 A: `claude plugin eval . --trust-plugin --no-publish --ablation none --runs 3 --concurrency 4 --threshold 0.8 --tag trigger --tag ux --scaffold --max-cost-usd 10 --json evals/results/local-a.json`. 기대: 14건이 잡히고 전부 0.8 이상, exit 0. 기존 11건이 하나라도 0.8 밑이면 기준선 `tests/eval/baseline-c010690.json`(11/11 통과)에서 회귀한 것이다(G5) — 원인을 찾기 전에는 다음 단계로 가지 않는다.
- [ ] **Step 2:** (CI run 46445266691 2건 모두 0.83 → 수정 뒤 run 46446859442에서 `pos-user-text-polish` 0.67, 재확인 대기) 단계 B(Task 10에서 정한 환경): `--tag flow --allow-tools Bash Write --max-cost-usd 6 --json evals/results/local-b.json`, 나머지 옵션은 Step 1과 같다. 기대: 2건이 잡히고 전부 0.8 이상.
- [x] **Step 3:** (단계 A 4.89 USD/상한 10, 단계 B 2.70 USD/상한 6 — 상한 안이라 조정 제안 없음) 실제 비용을 `implemented.md`에 적고, 상한(10·6 USD)과 크게 다르면 `eval.yml` 상한 조정을 사용자에게 제안한다(Assumptions의 비용 상한 항목).

### 마무리

- [x] 구현 경로 규칙의 최종 리뷰(브랜치 전체 diff 대상 적대적 verify)를 돌리고 blocker·major를 고친다. (Task 9 뒤 eval 전에 실행 — `implemented.md` 참조)
- [x] 요구사항별 결과를 실제 도구 결과와 대조해 보고한다(`implemented.md` 「요구사항별 결과」). 커밋·push·PR은 사용자가 정한다.
