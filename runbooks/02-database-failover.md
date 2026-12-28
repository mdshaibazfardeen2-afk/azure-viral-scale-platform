# Runbook 02 — Database failover & split-brain protection

**Symptoms:** SQL errors (timeouts / "connection not available"), login failures, high DTU/connection count.

## Detection
- Alert: SQL connection failures > N; DB CPU > 90 %; App Insights dependency failure rate.
- Azure SQL failover/HA events in the activity log.

## Immediate mitigation
1. Confirm the scope: single query vs whole database (`az sql db show`).
2. If a zone failover is under way: monitor `az sql server show --query "properties.primaryLocation"`.
3. Application: circuit breaker opens -> read-only fallback mode (serve cached pages; queue writes).
4. Check connection pools are capped — do not let replicas open unbounded pools.

## Diagnosis
- Run read health checks on the replica; check `sys.dm_exec_requests` for blocking.
- Check retries/jitter logs in App Insights.

## Recovery
- Failover command (documented, tested): `az sql server failover -g <rg> -n <server>` (or `az sql db failover` for the replica).
- Fail back: reverse command; verify app reconnects (connection strings use `<server>.database.windows.net`).

## Validation
- Writes accepted; error rate back to SLO; **measured RPO/RTO: <fill-in>**.

## Post-incident
- Update the challenge write-up / ADR with the measured RPO/RTO.
