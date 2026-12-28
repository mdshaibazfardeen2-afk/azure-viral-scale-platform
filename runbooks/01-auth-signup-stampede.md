# Runbook 01 — Auth & signup stampede

**Symptoms:** `/api/signup` and `/api/login` latency rises; 429/503 errors; CPU at 100 %; queue depth grows.

## Detection
- Alert: p95 on `/api/signup` > `<fill-in ms>` for 5 min; 5xx rate > 2 %.
- App Insights: exception spike; WAF logs showing bot traffic; Redis rate-limit counters.

## Immediate mitigation
1. Check WAF rate-limit rule is active: Front Door -> Security -> WAF policy -> rate limits (`<fill-in rule>`).
2. Confirm autoscale has reached max replicas; if capped and safe, raise `maxReplicas` (template param).
3. Check queue depth (`az servicebus queue show ...`); scale out consumer if needed.
4. If signup storms are bot-only, tighten the WAF rule (temporary) and note the change.
5. Do NOT disable password hashing or idempotency checks to "speed up".

## Diagnosis
- Top 3 operations by p95 in App Insights: `<query>`
- Cache hit ratio; duplicate signup attempts (idempotency keys in Redis).
- WAF blocked vs allowed counts by IP/ASN.

## Rollback / recovery
- Revert any temporary WAF change: `az deployment group create ... dev.bicepparam`.
- Drain queue; confirm welcome emails delivered.

## Validation
- p95 back under threshold; 5xx ~0; queue depth back to baseline.

## Post-incident
- Record peak RPS, replica timeline, time to recover, root cause. Update ADR/cost report if thresholds changed.
