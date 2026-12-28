# Runbook 05 — Observability under blindness

**Symptoms:** "the site is slow" — no obvious error, no clear cause.

## Detection
- p95 latency alert on the API (`<fill-in alert name>`), 5xx alert, replica-at-max alert, queue-depth alert.
- Application Insights: end-to-end transaction view (Front Door -> API -> SQL/Redis dependency).

## First 3 queries
1. Slowest operations: `requests | summarize p95=percentile(duration,95) by name | order by p95 desc`
2. Dependency failures: `dependencies | where success == false | summarize count() by target, resultCode`
3. Exceptions by type: `exceptions | summarize count() by type, outerMessage | order by count_ desc`

## Mitigation by dependency
- DB slow -> see runbook 02 (read replica, pool caps, query tuning).
- Redis slow/throttled -> check cache metrics; bypass cache with short TTL as a stopgap.
- CPU/replica saturation -> confirm autoscale rule; raise max replicas temporarily.
- External dependency -> circuit breaker; degrade to cached content.

## Validation
- p95 back under threshold; error budget burn stops; dashboard screenshot saved under `docs/evidence/`.

## Post-incident
- Add the missing alert if it was not caught automatically; record fault-injection -> alert -> diagnosis time.
