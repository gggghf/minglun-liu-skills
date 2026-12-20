# Evidence log — demo audit session 2026-12-20 (13:20–13:40 CST)

All entries are commands actually run in this session. Text reads and greps
only: the session's first directory listing of the source tree triggered an
execution-risk notice, so executing the solver, extracting archives, and
running git inside `repo/` were blocked pending approval. Runtime claims
from before this session are cited to their records, not re-measured.

## Version pinning

```
$ sha256sum main.py main-entry.py repo/main.py
5f7426e26c681a92c8f0e9b67cbced10903524eab9bb02bf68838f95c3789769  main.py
46f65d3c4f5d82d28770ebe35584a138f94768ee0714fa5e6b55aa2941f48c10  main-entry.py
9e477dba060f6728eedcf239ec4c0c56edbd1c07e1e149cdc87dce1ab8c19f4c  repo/main.py
$ wc -l main.py main-entry.py repo/main.py   -> 114 / 116 / 117
$ diff -q main.py repo/main.py               -> differ (exit 1)
```

## Secrets / dependency greps

```
$ grep -nE 'import|subprocess|eval|exec\(|open\(|socket|urllib|requests' main.py
1:import sys
$ grep -niE 'api[_-]?key|secret|token|password|passwd|private[_-]?key|BEGIN .*PRIVATE' \
    main.py main-entry.py STATUS-2026-12-15.md
no secret patterns
```
repo/main.py imports (read lines 1–3): `os`, `sys`, `glob` — stdlib only.

## "200 random graphs" claim — evidence search

```
$ grep -rIli --include='*.py' --include='*.log' --include='*.txt' --include='*.json' \
    -E 'edmonds|random.*graph|cross.?check' ~/workspace/makefun ~/workspace/improvements
(only fishing-game dossier.json files — unrelated)
$ grep -rn '200' skillhq-sample2-maxflow-audit-2026-12-17.md
11:- Prior evidence on file: 200 random graphs cross-checked against Edmonds-Karp, all matched; …
```
Result: the claim exists only as prose (STATUS-2026-12-15.md, sample audit,
lite README). No script, no raw log. **Marked UNVERIFIED in the demo.**

## Kit format (text read)

- RULES.txt: entries read `/input/<id>.in`, write `/output/<id>.out`;
  networks back-to-back, no count first; 6–7 networks/file; 2 s/test;
  line-by-line answer comparison.
- ex1-small.in → ex1-small.out: `23`, `5` (network 1 = CLRS graph, flow 23 ✓ hand-checked)
- ex2-edges.in → ex2-edges.out: `0, 11, 0, 3000000000, 2, 31`
  (network 2: 0→1:5 + 0→1:6 → 11 ✓ hand-checked; network 1: `2 0` → 0 ✓)
- p1-practice.out: 7 lines, max 27339568182 (capacities far below INF=2^62)
- payment-record-2026-12-17.md: fee $1.75 paid 2026-12-17T10:56:05Z;
  "kit 3 示例全对，p1 约 0.09s" (recorded 2026-12-17, raw logs not retained)

## Product facts (fetched 2026-12-20)

- Lite repo README (github.com/gggghf/minglun-liu-skills, commit 1e8ec1e):
  free 5-check (shipping inventory, secrets, external calls, tests actually
  run, stop conditions); contains the unverified "200 random graphs" line.
- SkillHQ product page (v1.0.1, €7.99, InStock, 0 sales/0 reviews):
  six faces (scope/shipping inventory, secrets, dependencies, tests &
  error paths, observability, rollback); structured report; read-only.
  Note: lite README says the full version "adds dependency, idempotency,
  observability and rollback depth" — the product page's six faces do not
  list idempotency as a separate face; demo quotes the product page.

## Hand-traced repro predictions (NOT executed — pending approval)

Solver: repo/main.py solve(), lines 92–106.

1. truncated.in `3 2 / 0 1 5 / 1 2`: nums=[3,2,0,1,5,1,2]; end=8;
   slices [0,1]/[1,2]/[5] → zip drops partial edge → edges=[(0,1,5)] →
   flow 0 → prints `0`, exit 0. Intended flow 5. SILENT WRONG ANSWER.
2. negative-id.in `3 2 / 0 -1 5 / 1 2 7`: head[-1] wraps to head[2];
   BFS sets level[2]=1 via wrapped index; augment finds no path and caps
   never change → outer loop repeats → NON-TERMINATION.
3. out-of-range.in `2 1 / 1 2 5`: head[2] with n=2 → IndexError, exit ≠ 0,
   no output file written.
4. trailing-token.in `3 2 / 0 1 5 / 1 2 7 / 4`: first network computes 5,
   then nums[pos+1] IndexError → crash before write → whole file lost.
5. valid.in `3 2 / 0 1 5 / 1 2 7`: prints `5`, exit 0 (control case).

Runner: repro/run_repro.sh (timeout 5 s per case; captures stdout, stderr,
exit code). Run it to replace these predictions with measured logs.

## 实测复现（2026-12-20 13:24 CST，主代理执行）
命令：sh repro/run_repro.sh ~/workspace/makefun/max-flow-blitz/repo/main.py
原始日志：evidence/repro-measured-2026-12-20.log
- valid.in：正常输出（见日志）
- truncated.in：exit 0，stdout "0"（真值 5）——静默错误答案，与手工追踪预测一致
- negative-id.in：exit 124（超时挂死）——与预测一致
- out-of-range.in：exit 1 IndexError（main.py:25）——响亮崩溃
- trailing-token.in：exit 1 IndexError（main.py:92）——响亮崩溃
预测全部被实测证实；「200 张随机图」声明仍无脚本/日志证据，保持 UNVERIFIED。
