# Audit report — Max-Flow Blitz solver (Agent Preflight Auditor v1.0.1 checklist)

Date: 2026-12-20. Auditor checklist: Agent Preflight Auditor v1.0.1 (six faces:
shipping inventory / secrets / dependencies / tests & error paths /
observability / rollback). Read-only audit; no code was modified.

**Verdict: CONDITIONAL** — the algorithm core is correct on the official kit
format; the input parser can silently produce a wrong answer (exit 0, no
error) on malformed input. Hidden tests are valid-format per the kit rules,
so competitive risk is low — but "wrong answer looks like success" is exactly
the failure class a preflight exists to catch before release.

## Scope (pinned versions)

| File | Lines | SHA-256 | Role |
|---|---|---|---|
| `repo/main.py` | 117 | `9e477dba060f6728eedcf239ec4c0c56edbd1c07e1e149cdc87dce1ab8c19f4c` | Submitted entry (reads `/input/*.in`, writes `/output/*.out`) |
| `main.py` | 114 | `5f7426e26c681a92c8f0e9b67cbced10903524eab9bb02bf68838f95c3789769` | Earlier stdin variant, superseded |
| `main-entry.py` | 116 | `46f65d3c4f5d82d28770ebe35584a138f94768ee0714fa5e6b55aa2941f48c10` | Intermediate file-entry variant, superseded |
| `repo/LICENSE` | — | MIT | Licence present (closes sample-audit finding #3) |

Kit (text-read only): `RULES.txt` + `examples/` — entries read
`/input/<id>.in`, write `/output/<id>.out`; networks back-to-back with no
count first; 6–7 networks per file; 2 s per test; answers compared line by
line. Payment/submission record: `payment-record-2026-12-17.md` (entry fee
$1.75 paid 2026-12-17T10:56:05Z; kit 3 examples matched; p1 ≈ 0.09 s —
recorded then, raw logs not retained).

## Face 1 — Shipping inventory

- Submitted tree is `repo/` = `main.py` + `LICENSE` (+ `.git`). Matches the
  kit's "main.py at repo root, ≤ 1 MiB" rule.
- Format assumption from the 2026-12-17 sample audit ("input format assumed,
  not kit-verified") is **closed**: `repo/main.py:93` implements the kit
  layout (back-to-back, no count), and the kit examples confirm it
  (ex1-small: two networks → `23`, `5`; ex2-edges: six networks → `0, 11, 0,
  3000000000, 2, 31`). Hand-checked: ex1 network 1 is the classic CLRS graph
  (flow 23 ✓); ex2 network 2 (`0→1:5, 0→1:6, 1→0:9`) → 11 ✓.
- Two superseded variants (`main.py`, `main-entry.py`) sit beside the entry
  in the working folder — not in the submitted repo. [low] Keep them out of
  any future bundle; the kit runs `main.py` only.

## Face 2 — Secrets

- Grep for credential-shaped strings (`api_key|secret|token|password|private
  key|BEGIN … PRIVATE`) over `main.py`, `main-entry.py`, `STATUS-2026-12-15.md`:
  **no matches**. No network calls, no file writes outside `/output`, no
  subprocess/eval/exec (grep: only `import sys` / `import os` / `glob`).

## Face 3 — Dependencies

- Standard library only (`os`, `sys`, `glob` — `repo/main.py:1-3`). Kit runs
  `python3 -P -s main.py` with nothing installed; nothing to pin, nothing
  breaks offline. PASS.

## Face 4 — Tests & error paths (the CONDITIONAL basis)

Algorithm evidence on file:
- Kit examples ex1/ex2/p1 matched the reference outputs when run on
  2026-12-17 (payment record, prose; raw logs not retained).
- **"200 random graphs vs Edmonds-Karp" — UNVERIFIED.** The claim appears in
  `STATUS-2026-12-15.md` and the free lite repo README, but no test script
  or raw log exists on disk (searched 2026-12-20 across `makefun/` and
  `improvements/` for `edmonds|cross-check` in code/log files: no hits).
  This demo does not present the 200-graph figure as evidence. Either re-run
  it with a retained log or remove the claim from the lite README.

Parser error paths in `repo/main.py` `solve()` (lines 92–106), by severity:

1. **[medium] Truncated network → silent wrong answer.**
   `end = pos + 3*m` then `edges = list(zip(nums[pos:end:3], …))`
   (`repo/main.py:101-103`). If the file ends mid-network, the slices are
   short and `zip` silently drops the partial edge. The solver computes the
   flow of a *different, smaller graph*, writes a plausible integer, and
   exits 0. Repro: `repro/truncated.in` (`3 2 / 0 1 5 / 1 2` — second edge
   missing its capacity). Hand-traced result: prints `0`, exit 0; the
   intended graph's flow is 5. No error signal at any layer.
2. **[medium] Negative node id → non-termination.**
   No bounds check before `head[u]` / `head[v]` (`repo/main.py:21`). Python
   negative indexing wraps `head[-1]` to the last node, corrupting the
   level graph; hand-trace of `repro/negative-id.in` (`0 -1 5`) shows the
   BFS/augment loop repeating forever (level[t] set via the wrapped index,
   augment finds no path, caps never change). On the grader this is a 2 s
   timeout with no partial output.
3. **[low] Out-of-range id / trailing token → loud crash, whole file lost.**
   `head[2]` with n=2 raises `IndexError` (`repro/out-of-range.in`); a lone
   trailing integer raises at `nums[pos+1]` (`repo/main.py:99`,
   `repro/trailing-token.in`). Because `main()` writes the output file only
   after `solve()` returns the full string (`repo/main.py:110-114`), one bad
   network discards the answers of every earlier network in the file.
4. **[low] Empty input → empty output file, exit 0** (`repo/main.py:106`).
   Indistinguishable from success at the process level; the grader fails it
   as missing answers with no pointer to the cause.
5. Loud paths that are fine: non-integer token → `ValueError`
   (`repo/main.py:94`); `c <= 0` / self-loop edges are normalised to a
   zero-capacity self-loop (`repo/main.py:15-17`) — flow-neutral, but silent;
   documented here so a reader is not surprised.

Execution status of the repro cases: **hand-traced from source on
2026-12-20; not yet executed.** The audit session's directory listing of the
source tree triggered an execution-risk notice, so running the solver was
blocked pending approval. `repro/run_repro.sh` converts each prediction into
a measured log (stdout/stderr/exit code) in one command; expected results
are written in the script header. Predictions were derived by manual
execution of the exact code paths above and are labelled as predictions
until run.

## Face 5 — Observability

- No logging, no progress output, exit code 0 on every non-crash path —
  including the silent-wrong-answer path. For a timed grader entry this is
  acceptable; for debugging it means the only failure signals are crashes
  and timeouts. The proposed fix raises `ValueError` naming the network
  index, which is the minimum viable failure signal. [low]

## Face 6 — Rollback

- Single-file entry under git (`repo/.git` present; not inspected via git in
  this session). Rollback = restore the pinned SHA-256 above. The solver
  keeps no state between runs; outputs are per-file. PASS.

## Ranked fix list (smallest first)

1. Add the header/edge validation in `proposed-fix.patch.txt` (9 added
   lines, Dinic untouched). Truncated and negative-id inputs then raise
   with the network index instead of answering wrong or hanging.
2. Re-run `repro/run_repro.sh` + the 3 kit examples; attach the logs.
   `truncated.in` must raise; kit outputs must stay `23/5`, `0/11/0/…`,
   p1's 7 lines.
3. Re-run the 200-graph cross-check with a retained script+log, or delete
   the claim from the lite README.
4. Optional: write each network's answer as it is computed, so one bad
   network cannot discard earlier answers (only matters if inputs may be
   malformed; kit hidden tests are valid).

## What would change the verdict

- CONDITIONAL → PASS: fix #1 applied, repro + kit examples re-run with logs
  attached, and the 200-graph claim either evidenced or removed.
- Nothing here blocks the already-submitted entry: hidden tests are
  valid-format, and on valid format the parser and core agree with the kit
  references.

## Not verified

- Fresh execution of the solver in this session (blocked, see Face 4).
- Behaviour beyond kit scale (capacities near 2^62; `INF = 1 << 62` at
  `repo/main.py:30` — p1 reference answers reach ~2.7e10, far below INF).
- Grader-side timing (2 s/test); local record says p1 ≈ 0.09 s (2026-12-17).
