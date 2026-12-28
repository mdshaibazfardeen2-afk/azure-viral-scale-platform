# ADR 0003 — Front Door + Redis + Service Bus for the viral spike

**Status:** Accepted

## Context

At 10M users the traffic is mostly: (a) static assets, (b) repeated reads, (c) login/signup bursts,
(d) bot/credential-stuffing traffic. Serving all of it from the origin collides with connection pools and
CPU-bound password hashing.

## Decision

1. **Azure Front Door (Standard)** in front of everything:
   - global TLS + edge caching of static assets (long `max-age`, versioned filenames);
   - **WAF managed rules** + **rate limiting** per IP on `/api/login` and `/api/signup` (bot/credential
     stuffing);
   - single origin group pointing at the Container App FQDN.
2. **Azure Managed Redis**:
   - sessions, hot reads (`cache-aside`, short TTL), idempotency keys and rate-limit counters;
   - protects the database from read storms.
3. **Azure Service Bus queue** (`signup-emails`):
   - signup handler writes user row + enqueues welcome email, returns 201 immediately;
   - a queue consumer processes emails with retries — no SMTP latency in the request path.
4. **Application side**:
   - idempotency key on signup (Redis `SETNX`, 24 h TTL);
   - password hashing cost tuned so the autoscaler can keep up (revisit bcrypt cost vs CPU);
   - circuit breaker + retry with jitter for DB and Redis calls.

## Consequences

- Origin sees only cache misses, writes and dynamic API calls.
- WAF rate limiting can reject legitimate bursts too — thresholds are a tunable parameter, documented in the
  runbook.
- Redis becomes important: enable high availability (two nodes) in prod for the SLA and replication. In dev Redis is **off by default** (`deployRedis = false`); enable a single non-HA Balanced_B0 instance (no SLA) when the app needs a cache.
- Cache-aside means stale reads up to TTL — acceptable for profiles, not for auth state.

## Alternatives considered

| Option | Why not |
|---|---|
| Azure API Management | Great for rate limits/keys, but adds cost/complexity; Front Door WAF covers the starter |
| No cache, bigger DB | Scales vertically only, hits SKU ceiling and cost wall |
| Client-side throttling only | Bots ignore it; server-side enforcement is required |
