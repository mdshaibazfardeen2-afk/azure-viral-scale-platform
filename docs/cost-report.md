# Cost report — baseline vs viral spike

> **Estimates only** (UK South, list prices, December 2026 - Azure Managed Redis figures are per node from the Azure Retail Prices API, UK South, Dec 2026). Replace with the
> [Azure Pricing Calculator](https://azure.microsoft.com/pricing/calculator/) export for your subscription
> before quoting any number. Figures below are illustrative and rounded.

## Baseline — 10k users, cheapest viable setup (`dev.bicepparam`)

| Resource | SKU | Monthly estimate |
|---|---|---|
| Container Apps | Consumption, min 0 replicas, ~0.25 vCPU average | £5 – £15 |
| Azure SQL Database | Basic / S0 (5–10 DTU) | £4 – £12 |
| Azure Managed Redis (optional) | **Off by default** in dev (`deployRedis = false`); enable only if the app needs a cache — Balanced_B0 (0.5 GB), 1 node, high availability off (dev/test only) | £0 off; ~$13 (≈ £10) if enabled |
| Azure Front Door | Standard (base fee + requests) | ~£30 |
| Service Bus | Basic, 1 queue | ~£1 |
| Log Analytics + App Insights | Pay-as-you-go, 30-day retention, small ingest | £5 – £20 |
| **Total baseline** | | **~£45 – £80 / month** (Redis off; add ~£10 if enabled) |

## Viral scenario — 10M users over a campaign

| Resource | What scales | Estimate for the spike window |
|---|---|---|
| Container Apps | 2 → 30 replicas during the peak; back down after | ~£30 – £80 per day at peak |
| Azure SQL | General Purpose + read replica | ~£150 – £400 / month (or days, if scaled temporarily) |
| Azure Managed Redis | Balanced_B1 (1 GB) with high availability (2 nodes) ~ $54/mo; scale up to Balanced_B3 HA ~ $110/mo | ~£41 – £85 / month |
| Front Door | requests + egress from edge cache | ~£100 – £300 in the spike month |
| Service Bus | Standard | < £10 |
| Log Analytics | higher ingest, sampling on traces | £50 – £150 |
| **Total spike month** | | **~£370 – £1,030** |

## Scaling shape — linear vs sub-linear

| Component | Scaling behaviour | Notes |
|---|---|---|
| Container Apps | near-linear with traffic (per replica) | biggest variable cost; bounded by `maxReplicas` |
| Front Door cache | sub-linear (edge cache absorbs repeats) | cheaper than serving the same bytes from the origin |
| Redis | fixed size until it needs an SKU step | protects the DB more than it costs |
| SQL | step-change by SKU, then read replica | connection pooling keeps the SKU lower for longer |
| Service Bus | linear but tiny | absorbs bursts without compute cost |

## FinOps controls

- **Budget alert** on the resource group (e.g. 50% / 80% / 100% of monthly budget) + Action Group email.
- **Hard guardrails**: `maxReplicas` cap on Container Apps; SQL auto-pause (serverless) or low SKU in dev;
  Managed Redis is off by default in dev (`deployRedis = false`; enable Balanced_B0 with high availability off only if the app needs a cache); deployment stops if cost forecast exceeds the cap.
- **Degradation mode**: if the cost threshold is hit, turn off non-essential jobs (analytics, exports) and
  serve a cached read-only home page.
- **Spot / reservations**: reserved instances for a steady prod baseline once traffic is known; spot is not
  suitable for the primary API.
- **Idle dev**: scale-to-zero Container Apps + serverless SQL means dev costs near zero on quiet days; the cache is off by default in dev (`deployRedis = false`) — enable a Balanced_B0 instance (~$13/month) only if the app needs it.

## Measured results (fill in after the load test)

| Metric | Baseline | Spike | Source |
|---|---|---|---|
| Peak concurrent users (k6 VUs) | `todo` | `todo` | `load-tests/results/` |
| p95 latency | `todo` | `todo` | App Insights |
| Error rate | `todo` | `todo` | App Insights |
| Max replicas reached | `todo` | `todo` | Container Apps metrics |
| Monthly cost (est.) | ~£60–£90 | `todo` | Cost Management export |
