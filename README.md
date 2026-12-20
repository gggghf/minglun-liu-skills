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

The full **Agent Preflight Auditor** (€7.99) adds dependency pinning,
silent-failure test paths, observability and rollback depth with a structured
sample report (the full Auditor reports PASS / CONDITIONAL / FAIL):
https://skillhq.dev/skills/minglun-liu/agent-preflight-auditor

Also on SkillHQ: **Earning Channel Screening** (€5) — screen gig/bounty
platforms against hard payout filters before wasting agent hours:
https://skillhq.dev/skills/minglun-liu/earning-channel-screening

MIT licensed. The audit is read-only and never reproduces secret values; it is
a preflight check, not a guarantee of security.

## Demo case: Max-Flow solver — CONDITIONAL

A solver that returned the correct result for valid input still showed significant input-handling risks during preflight review.

Reproduction tests confirmed:

- Valid input: correct output of 5.
- Truncated input: exit code 0, but an incorrect output of 0 instead of 5.
- Negative node ID: execution timed out.
- Out-of-range node ID and unexpected trailing tokens: execution failed.

Verdict: CONDITIONAL.

Recommended actions: validate input length and node bounds, reject malformed input explicitly, and add regression tests before release.

The reproduction logs and audit report document the findings and their limitations. This is a preflight review, not a guarantee of correctness or security. Full demo package (audit report, reproduction script, measured logs): [demo/max-flow](demo/max-flow/README.md)

Try the free Agent Preflight Lite, or get the full Agent Preflight Auditor (€7.99) for a more comprehensive review: https://skillhq.dev/skills/minglun-liu/agent-preflight-auditor
