# minglun-liu-skills

Free Claude Code plugins by minglun liu.

## agent-preflight-lite

Catch agent setup problems before they become incidents. A free 5-check
preflight for AI agent repositories: shipping inventory, secrets, external
calls, tests actually run, stop conditions. Evidence-backed GO / CONDITIONAL /
NO-GO verdict.

Install:

```
/plugin marketplace add gggghf/minglun-liu-skills
/plugin install agent-preflight-lite@minglun-liu-skills
```

The full **Agent Preflight Auditor** (€7.99) adds dependency, idempotency,
observability and rollback depth with a structured sample report:
https://skillhq.dev/skills/minglun-liu/agent-preflight-auditor

Also on SkillHQ: **Earning Channel Screening** (€5) — screen gig/bounty
platforms against hard payout filters before wasting agent hours:
https://skillhq.dev/skills/minglun-liu/earning-channel-screening

MIT licensed. The audit is read-only and never reproduces secret values; it is
a preflight check, not a guarantee of security.

## Demo case: Max-Flow solver — CONDITIONAL

A Max-Flow solver looked ready to ship, but the preflight verdict was **CONDITIONAL**. The blocker was not the algorithm — it was a **silent-failure parser**: malformed input could be accepted or dropped without a clear error, so a wrong result could look like a successful run.

- **Evidence:** the solver was checked against **200 random graphs** to separate algorithm correctness from input-handling risk.
- **Minimal fix:** make the parser fail loudly on malformed input instead of silently continuing, add a regression test for that case, and re-run the checks — no solver rewrite needed.

Want the same evidence-backed GO / CONDITIONAL / NO-GO check on your agent repository? Get the full **Agent Preflight Auditor** (€7.99): https://skillhq.dev/skills/minglun-liu/agent-preflight-auditor
