# Challenge 02 — Database failover & split-brain protection

**Scenario:** the primary database zone goes down mid-campaign. What happens to signups and logins?

## What to implement

- Azure SQL zone-redundant configuration or a documented failover plan with **RPO / RTO** stated.
- Read replica (or readable secondary) for read-heavy paths; connection retry with exponential backoff + jitter.
- Circuit breaker around DB calls; a **read-only fallback mode** (serve cached pages, queue writes).
- Connection pooling caps: pool per replica x replicas <= DB connection limit.

## Failure test

1. Simulate by failing over the SQL server (`az sql server failover ...`) or blocking the app's DB access
   (NSG rule / firewall) for 60 s during a small load test.
2. Measure: error rate, time to recovery, whether writes were lost (RPO) and how long traffic was degraded (RTO).
3. Document in the runbook; include the exact commands used to fail over and to fail back.

## Done when

- Runbook `runbooks/02-database-failover.md` has measured RPO/RTO, not guesses.
