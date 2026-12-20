# Agent Preflight — Catching a silent parser failure before release

> Demo case for the Agent Preflight Auditor.
> Audit date 2026-12-20. Full report: `audit-report.md`.
> Reproduction: `repro/run_repro.sh` (see "Evidence status" below).

## The setup

A Max-Flow solver (Dinic, flat arrays, 117 lines, standard library only) was
about to be submitted to a paid contest: 64 hidden networks, exact max flow,
ranked by speed. The algorithm was the least of its problems.

**Preflight verdict: CONDITIONAL.** The core was right; the input parser
could fail *silently* — produce a wrong answer that looks exactly like a
successful run.

## The bug the preflight caught

The submitted parser reads networks back-to-back and builds each edge list
with sliced `zip()`:

```python
end = pos + 3 * m
edges = list(zip(nums[pos:end:3], nums[pos + 1:end:3],
                 nums[pos + 2:end:3]))
```

If the input file ends in the middle of a network, the slices come up short
and `zip` quietly drops the partial edge. The solver then computes the flow
of a smaller graph than the one in the file, writes a plausible integer, and
exits 0. Nothing anywhere says "this input was malformed".

Feed it this (second edge missing its capacity):

```
3 2
0 1 5
1 2
```

- Expected behaviour: reject the input.
- Actual behaviour (hand-traced from source; run `repro/run_repro.sh` to
  measure it): prints `0`, exit code 0. The intended graph's flow is 5.

Two neighbouring failure modes from the same missing validation:

- A negative node id (`0 -1 5`) wraps through Python's negative indexing
  (`head[-1]`) and corrupts the level graph — hand-trace shows the
  augment loop never terminating.
- An out-of-range id crashes loudly (`IndexError`) — better than silent,
  but because the output file is written only after the whole input parses,
  one bad network discards every earlier answer in the file.

## Why this is a preflight catch, not a code-review nit

The contest's hidden tests are valid-format, so this solver would likely
have scored fine. That is not the point. The point is the *class* of
failure: **wrong output, success exit code, no signal**. In an agent repo
the same class looks like a test suite that never actually runs, a deploy
script that swallows a failed step, or a parser that drops the record it
could not read. You find it by auditing error paths on purpose, not by
reading the happy path harder.

## The fix (9 lines, no rewrite)

Validate before computing: header complete, `end` within the token count,
every edge's ids in `[0, n)` and capacity non-negative — raise `ValueError`
naming the network index otherwise. Full text: `proposed-fix.patch.txt`.
The Dinic core is untouched, and valid inputs are unaffected by
construction.

## Evidence status (read this before quoting numbers)

- Kit format and examples: read from the official kit text; ex1/ex2
  reference outputs hand-checked against the graphs (`23/5`,
  `0/11/0/3000000000/2/31`).
- Kit examples matched when run on 2026-12-17 (submission record; raw logs
  not retained).
- The often-quoted "200 random graphs vs Edmonds-Karp" figure is
  **unverified**: no script or log survives on disk. This demo does not use
  it as evidence. (A preflight that cannot show its evidence should say so
  — including about itself.)
- The repro cases above were hand-traced from the pinned source
  (SHA-256 in `audit-report.md`), then executed on 2026-12-20:
  `repro/run_repro.sh` measured results match the predictions exactly
  (valid → 5; truncated → exit 0, output 0 instead of 5; negative-id →
  timeout; out-of-range / trailing-token → crash). Raw log:
  `evidence/repro-measured-2026-12-20.log`. The audit identified the
  input-handling risks; the reproduction runs confirmed them — the two
  are not the same claim.

## Free Lite vs the full Auditor

**agent-preflight-lite (free, MIT)** — a 5-check preflight for agent repos:
shipping inventory, secrets, external calls, tests actually run, stop
conditions. Evidence-backed GO / CONDITIONAL / NO-GO verdict.
Install: `/plugin marketplace add gggghf/minglun-liu-skills`, then
`/plugin install agent-preflight-lite@minglun-liu-skills`.

**Agent Preflight Auditor (€7.99, SkillHQ, v1.0.1)** — the full six-face
audit used for this demo: scope & shipping inventory, secrets, dependencies,
tests & error paths (including silent-failure paths like the one above),
observability, and rollback. You get a structured report — verdict first,
then the evidence (commands run, files read, counts), ranked blockers, and a
fix list you can hand to your coding agent. The audit is read-only: it
inspects and runs tests, reports fixes, and does not modify your code.

What the full version does **not** do (v1.0.1): it is a general pre-release
checklist, not a format-specific linter — no strict YAML/frontmatter parsing
step and no Windows/PowerShell permission-rule matching. It will not prove
your program correct; it will show you, with evidence, where it can fail
quietly.

## Reproduce it yourself

1. Take `repo/main.py` from the Max-Flow Blitz working folder (SHA-256
   `9e477dba…f4c`, see `audit-report.md`).
2. `sh repro/run_repro.sh /path/to/main.py` — compare each case against the
   expected results in the script header.
3. Apply `proposed-fix.patch.txt`, re-run: `truncated.in` and
   `negative-id.in` must raise; `valid.in` must still print `5`.
