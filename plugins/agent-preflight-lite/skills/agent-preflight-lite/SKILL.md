---
name: agent-preflight-lite
description: Free lite preflight check for an AI agent, bot or automation repo before you run it unattended. Five checks, evidence-backed verdict.
---

# Agent Preflight Lite

Run these five checks on the target repository and report a verdict first
(GO / CONDITIONAL / NO-GO), then the evidence. Read-only: inspect and run
tests, do not modify the audited code. Never reproduce secret values.

1. **Shipping inventory** — list what will actually be published or executed;
   flag stray logs, backups, data dumps and unexpected entry points.
2. **Secrets** — scan shipping files for credential-shaped strings; keys must
   come from the environment, `.env.example` placeholders only.
3. **External calls** — enumerate every network/API call the program can make
   and what happens when each service is down.
4. **Tests actually run** — run the test suite, report pass/fail counts and
   duration; "tests exist" is not evidence.
5. **Stop conditions** — retry caps, timeouts, heartbeat/logging, and how the
   run is undone (rollback / credential revocation).

Output: verdict, scope audited, evidence per check, findings with severity and
concrete fixes, what could not be verified, smallest next step.

---
This is the free lite version. The full **Agent Preflight Auditor** adds
dependency pinning review, idempotency and error-path checks, observability
and rollback depth, and a structured sample report:
https://skillhq.dev/skills/minglun-liu/agent-preflight-auditor
