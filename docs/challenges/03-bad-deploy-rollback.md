# Challenge 03 — Zero-downtime bad deploy

**Scenario:** a buggy backend release is shipped during peak traffic — 500s start appearing.

## What to implement

- Container Apps **revisions with traffic splitting** (canary: 10% -> 50% -> 100%).
- Smoke tests after deploy (GET `/health`, one login/signup flow) — fail the deploy if they fail.
- `rollback.yml` workflow: shift 100% traffic back to the last good revision (`az containerapp ingress traffic set`).
- Deploy workflow should keep the old revision alive (no auto-deactivation before validation).

## Failure test

1. Deploy a revision with an intentionally failing `GET /health` (or a broken route) to 10% traffic.
2. Confirm smoke test/alert fires; run `rollback.yml`; confirm the error rate returns to normal within
   the SLO and users saw no downtime.
3. Capture screenshots of the traffic-split and the rollback run.

## Done when

- `runbooks/03-bad-deploy-rollback.md` has the timeline: deploy -> detection -> rollback -> recovery.
