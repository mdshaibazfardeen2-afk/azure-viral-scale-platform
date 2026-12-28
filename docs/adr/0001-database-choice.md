# ADR 0001 — Azure SQL as the primary database

**Status:** Accepted (starter decision — replace with your app's data shape if different)

## Context

The app stores users, sessions, profiles and event data. During a viral spike the database is the most
likely bottleneck: connection exhaustion and read saturation are the classic failure.

## Decision

- **Azure SQL Database** is the primary transactional store.
- Reads go through **Azure Managed Redis** first (cache-aside); the database sees writes and cache misses.
- In prod, read-heavy queries can use a **read replica** (planned — not in the Bicep yet); retries with exponential backoff + jitter and a
  circuit breaker are **planned** (not in the app yet).
- High-volume, non-critical data (signup welcome emails, analytics events) is **queued** on Service Bus and
  written asynchronously, not in the request path (queue defined in Bicep; producer/consumer **planned**).
- Document/event shapes with no relational join requirements could later move to **Cosmos DB / Table Storage**
  — this is the escape hatch, not the starting point.

## Consequences

- Connection pooling is mandatory (**planned** — not in the app yet): cap the pool per instance, use a warm pool, and size Container Apps
  replicas × pool ≤ database connection limit.
- Relational schema changes need migrations.
- Dev uses the Basic tier (not serverless); scale up to General Purpose only in prod.

## Alternatives considered

| Option | Why not (for the default) |
|---|---|
| Cosmos DB | Great horizontal scale, but the signup/login model is relational and the team knows SQL; higher cost/ops for the baseline |
| MySQL / PostgreSQL Flexible Server | Valid alternative — same failure patterns (pooling, replicas, retries) |
| Table Storage only | Cheap and fast, but no relational integrity or joins |
