# Runbook 03 — Zero-downtime bad deploy

**Symptoms:** 5xx/exception spike right after a deployment; smoke test failed; p95 jumps.

## Detection
- GitHub Actions `deploy.yml` smoke step fails, or App Insights failure rate alert fires within minutes.
- Container Apps revision metrics show the new revision erroring.

## Immediate mitigation
1. Identify the previous good revision: `az containerapp revision list -g <rg> -n <app> -o table`.
2. Shift 100 % traffic to it (or run `rollback.yml`):
   `az containerapp ingress traffic set -g <rg> -n <app> --revision-weight <good-rev>=100`
3. Confirm the bad revision has 0 % traffic.

## Diagnosis
- Compare revisions: image tag, env vars, exceptions in App Insights for the new revision.

## Rollback
- `rollback.yml` workflow with the good revision name `<fill-in>`; record the run URL.

## Validation
- Error rate and p95 back to baseline; smoke test passes.

## Post-incident
- Add a regression test/smoke step for the failure; record timeline (deploy -> detect -> rollback -> recovered).
