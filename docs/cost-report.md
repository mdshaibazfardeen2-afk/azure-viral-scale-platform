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
| Azure Front Door | Standard — base fee ~$35/month (≈ £27) + requests. Front Door Premium (~$330/month base, needed for WAF managed rules/bot protection) is **not deployed** | ~£30 |
| Service Bus | Basic, 1 queue | ~£1 |
| Log Analytics + App Insights | Pay-as-you-go, 30-day retention, small ingest | £5 – £20 |
| **Total baseline** | | **~£45 – £80 / month** (Redis off; add ~£10 if enabled) |

## Viral scenario — 10M users over a campaign

| Resource | What scales | Estimate for the spike window |
|---|---|---|
| Container Apps | 2 → 30 replicas during the peak; back down after | ~£30 – £80 per day at peak |
| Azure SQL | General Purpose; read replica **planned** (not in the Bicep yet) | ~£150 – £400 / month (or days, if scaled temporarily) |
| Azure Managed Redis | Balanced_B1 (1 GB) with high availability (2 nodes) ~ $54/mo; scale up to Balanced_B3 HA ~ $110/mo | ~£41 – £85 / month |
| Front Door | requests + egress from edge cache | ~£100 – £300 in the spike month |
| Service Bus | Standard | < £10 |
| Log Analytics | higher ingest, sampling on traces | £50 – £150 |
| **Total spike month** | | **~£370 – £1,030** (assumes **1 day at peak**) |

> The spike total assumes **1 day at peak**. Each additional peak day adds about **£30 – £80** (Container Apps at the peak rate); the other rows are monthly estimates.

## Scaling shape — linear vs sub-linear

| Component | Scaling behaviour | Notes |
|---|---|---|
| Container Apps | near-linear with traffic (per replica) | biggest variable cost; bounded by `maxReplicas` |
| Front Door cache | sub-linear (edge cache absorbs repeats) | cheaper than serving the same bytes from the origin |
| Redis | fixed size until it needs an SKU step | protects the DB more than it costs |
| SQL | step-change by SKU, then read replica (planned) | connection pooling (planned) keeps the SKU lower for longer |
| Service Bus | linear but tiny | absorbs bursts without compute cost |

## FinOps controls

- **Budget alert** on the resource group (e.g. 50% / 80% / 100% of monthly budget) + Action Group email — **planned**, not in the Bicep yet.
- **Hard guardrails**: `maxReplicas` cap on Container Apps; SQL low SKU (Basic) in dev;
  Managed Redis is off by default in dev (`deployRedis = false`; enable Balanced_B0 with high availability off only if the app needs a cache). The cost-forecast stop is **planned**, not in the Bicep/workflow yet.
- **Degradation mode** (**planned** — not in the Bicep yet): if the cost threshold is hit, turn off non-essential jobs (analytics, exports) and
  serve a cached read-only home page.
- **Spot / reservations**: reserved instances for a steady prod baseline once traffic is known; spot is not
  suitable for the primary API.
- **Idle dev**: scale-to-zero Container Apps keeps compute cost low on quiet days, but dev is not zero-cost — the **Front Door base fee still applies** (~$35 / ~£27 per month) and dev uses **Azure SQL Basic** (not serverless). The cache is off by default in dev (`deployRedis = false`) — enable a Balanced_B0 instance (~$13/month) only if the app needs it.

## Measured results (fill in after the load test)

| Metric | Baseline | Spike | Source |
|---|---|---|---|
| Peak concurrent users (k6 VUs) | `todo` | `todo` | `load-tests/results/` |
| p95 latency | `todo` | `todo` | App Insights |
| Error rate | `todo` | `todo` | App Insights |
| Max replicas reached | `todo` | `todo` | Container Apps metrics |
| Monthly cost (est.) | TODO: Fardeen to fill | TODO: Fardeen to fill | Cost Management export |
