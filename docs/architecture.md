# Architecture

## Overview

```mermaid
flowchart LR
  U[Users] -->|HTTPS| AFD["Azure Front Door Standard<br/>CDN, WAF planned"]
  AFD --> CA[Azure Container Apps<br/>API · autoscale HTTP + CPU]
  CA --> SQL[("Azure SQL<br/>primary, read replica planned")]
  CA --> REDIS[(Azure Managed Redis)]
  CA --> SB[[Azure Service Bus<br/>signup-emails queue]]
  CA --> MI[User-Assigned<br/>Managed Identity]
  CA --> AI[Application Insights]
  AI --> LAW[Log Analytics]
  CA -. metrics .-> AI
  GH[GitHub Actions<br/>OIDC deploy] --> AFD
```

## Components

| Component | Dev (cheap baseline) | Prod (viral-ready) | Why |
|---|---|---|---|
| Azure Front Door (Standard) | 1 endpoint / route, origin `/health` probe — **defined in Bicep**. No WAF policy attached yet (planned) | WAF custom rules + rate limiting (planned; Standard supports custom rules only — managed rule sets / Bot Manager need Premium) | global TLS, CDN |
| Azure Container Apps | min 0 / max 3, 0.25 vCPU | min 2 / max 30, HTTP concurrency + CPU rules | scale-to-zero cheap baseline, fast scale-out on spike |
| Azure SQL | Basic | General Purpose; read replica **planned** (not in the Bicep yet) | relational integrity, read scale-out for read-heavy paths |
| Azure Managed Redis | **Off by default** in dev (`deployRedis = false`) — enable Balanced_B0 (high availability off, dev/test only) if the app needs a cache | Balanced_B1 with high availability (two nodes) | sessions, hot reads (cache-aside), rate-limit counters |
| Azure Service Bus | Basic namespace + queue | Standard namespace | decouples slow work (welcome emails, events) from the request path |
| Log Analytics + App Insights | 30-day retention — defined in Bicep | + alerts, dashboards (**planned** — not in the Bicep yet) | distributed tracing; p95/p99 alerts and error budget (**planned**) |
| Managed Identity | user-assigned, attached to the Container App (defined in Bicep) | same | planned: RBAC/data-role access to SQL/Redis (no role assignments yet); Key Vault **planned** |

## Request path during a spike

1. **Front Door** terminates TLS and serves cached static assets from the edge. *(Planned)* a WAF policy
   would rate-limit `/api/login` and `/api/signup` and block abusive traffic before it reaches the origin —
   custom rules work on Front Door Standard; managed rule sets and Bot Manager need Premium.
2. **Container Apps** scales horizontally (HTTP rule; + CPU rule when `minReplicas > 0`). Stateless API design:
   sessions in Redis, uploads in Blob Storage (**planned** — not in the Bicep yet), slow work on Service Bus
   (queue defined; consumer **planned**).
3. **Database** gets only the queries it must serve: reads go to Redis first; read-heavy queries can use a
   read replica (planned); connection pooling, retries with exponential backoff + jitter and a circuit breaker
   are **planned** (not in the app yet).
4. **Queue**: the `signup-emails` queue is defined in Bicep; writing to it and the consumer are **planned**
   (the starter API does not send email yet), so a signup storm will not turn into synchronous SMTP latency.

## Failure modes mapped to controls

| Failure | Control | Evidence |
|---|---|---|
| Signup storm (CPU from hashing) | WAF rate limit (planned), queue backlog, autoscale | k6 spike output + App Insights |
| SQL connection exhaustion | pool caps, retries with jitter, circuit breaker (**planned**) | runbook 02, test output |
| Zone outage | SQL failover / read-only fallback mode (**planned**) | documented RPO/RTO (ADR) |
| Bad deployment | revision traffic split → rollback workflow | `rollback.yml` run link |
| Compromised container | Managed Identity; VNet present — least-privilege RBAC and Private Endpoints **planned** (pe-subnet exists, no endpoint resources yet) | ADR 0004 |
| "Site is slow" with no logs | App Insights (defined in Bicep); p95/p99 alerts and dashboard **planned** | dashboard screenshot |

## Related documents

- [ADR 0001 — Azure SQL vs Cosmos DB](adr/0001-database-choice.md)
- [ADR 0002 — Container Apps vs App Service vs AKS](adr/0002-compute-platform.md)
- [ADR 0003 — Front Door + Redis + queue for the spike](adr/0003-edge-caching-and-rate-limiting.md)
- [ADR 0004 — Identity and secrets (OIDC + Managed Identity)](adr/0004-identity-and-secrets.md)
- [Cost report](cost-report.md)
