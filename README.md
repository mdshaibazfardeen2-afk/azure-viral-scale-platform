# Azure Viral-Scale Platform — Azure Cloud Engineering Capstone

**Author:** Md Shaibaz Fardeen — GitHub [@mdshaibazfardeen2-afk](https://github.com/mdshaibazfardeen2-afk)

## Current status

| Area | Status |
|---|---|
| Infrastructure code (Bicep) | ✅ Compiles — all modules and both `.bicepparam` files validated |
| Starter API (`app/backend/`) | ✅ Runs locally — `/health`, `/api/signup` (with idempotency) and `/api/login` smoke-tested |
| Azure deployment | ⏳ **Not yet deployed** — no Azure resources exist; `deploy.yml` only runs when started manually |
| Load tests | ⏳ Pending — k6 script ready, no results recorded yet (`load-tests/results/` — TODO: Fardeen to fill) |
| Evidence (screenshots, chaos drill) | ⏳ Pending — TODO: Fardeen to fill (`docs/evidence/`) |
| Full-stack app (frontend + real backend + database) | ⏳ To be added — the repo currently has a starter backend API only |

A full-stack application (frontend + backend + database) **designed to deploy to Microsoft Azure**, with
Infrastructure-as-Code (Bicep), GitHub Actions CI/CD (OIDC — no stored Azure credentials; the SQL admin password is a GitHub secret), observability, load testing
and chaos-engineering runbooks. It is designed to start at the **cheapest baseline** that serves ~10,000
users and answers one question:

> **The site goes viral — 10 million users in minutes. What breaks, what scales, what degrades, and how fast
> does it recover?**

This repository is the delivery of the **Azure Cloud Engineering Challenge** (see
[`docs/challenge-brief.md`](docs/challenge-brief.md)).

---

## Architecture

```
                 ┌──────────────────────────────────────────────────────────────┐
 Users ──HTTPS──▶│  Azure Front Door (Standard) — WAF rules planned             │
                 │   • global edge + static asset caching                       │
                 │   • WAF: not deployed yet; managed/bot rules need Premium    │
                 └──────────────────────────┬───────────────────────────────────┘
                                            │ origin
                 ┌──────────────────────────▼───────────────────────────────────┐
                 │  Azure Container Apps (stateless API, HTTP + CPU autoscale) │
                 │   • min replicas 0 (dev) / 2 (prod)   • up to N replicas     │
                 └───────┬──────────────────┬──────────────────┬────────────────┘
                         │                  │                  │
             ┌───────────▼──────┐  ┌────────▼────────┐  ┌──────▼──────────────┐
             │ Azure SQL        │  │ Azure Managed   │  │ Azure Service Bus   │
             │ (primary DB;     │  │ Redis           │  │ (queue: signup-     │
             │  replica planned)│  │ sessions/limits │  │  emails, events)    │
             └──────────────────┘  └─────────────────┘  └─────────────────────┘
                         │
             ┌───────────▼──────────────────────────────┐
             │ Azure Monitor + Application Insights     │
             │ + Log Analytics (traces; alerts planned) │
             └───────────────────────────────────────────┘
   Identity: User-Assigned Managed Identity + GitHub OIDC (no credentials in code; the SQL admin password is a GitHub secret)
```

More detail: [`docs/architecture.md`](docs/architecture.md) ·
Decisions: [`docs/adr/`](docs/adr/) · Cost: [`docs/cost-report.md`](docs/cost-report.md)

---

## Repository layout

```
azure-viral-scale-platform/
├── README.md                     ← you are here
├── app/                          ← app code — starter backend API only (add your frontend + database)
│   └── backend/                  ← starter Node.js API (swap in your own app)
├── infra/
│   └── bicep/
│       ├── main.bicep            ← composition (resource group scope)
│       ├── modules/              ← network, identity, observability, cache, database, messaging, compute, frontdoor
│       └── environments/         ← dev.bicepparam (cheap) / prod.bicepparam (scaled)
├── .github/workflows/            ← validate.yml, deploy.yml (OIDC), rollback.yml
├── load-tests/                   ← k6 script: baseline → viral spike
├── runbooks/                     ← incident playbooks (5 challenges)
├── docs/
│   ├── challenge-brief.md        ← the 2-week assignment brief
│   ├── architecture.md
│   ├── cost-report.md            ← baseline vs spike projections
│   ├── deployment.md             ← OIDC + Azure setup
│   ├── grading-rubric.md
│   ├── adr/                      ← Architecture Decision Records
│   └── challenges/               ← the 5 challenge specs
└── .gitignore
```

---

## The scenario

**Baseline (month 0):** 10,000 sign-ups/logins — cheapest viable resources (`dev.bicepparam`):
scale-to-zero Container App, Azure Managed Redis off by default (`deployRedis = false`; enable Balanced_B0 if the app needs a cache), Basic/S0 Azure SQL, Front Door, Log Analytics.

**The viral moment:** traffic jumps from 10k → 10M users in minutes. Naive single-VM / Basic App Service
deployments collapse: CPU saturates, SQL connection pools exhaust, bcrypt/Argon2 signup storms become a
self-inflicted DoS, origin egress explodes.

**What this platform does (and what you must prove with load tests and chaos drills):**

| Layer | Baseline | During spike |
|---|---|---|
| Compute | Container App, min 0 / max 3, HTTP autoscale | min 2 / max 30, KEDA HTTP + CPU rules, pre-warmed replicas |
| Edge | Front Door Standard: endpoint, origin `/health` probe, CDN caching of static assets | *(Planned)* WAF custom rules + per-IP rate limiting; managed rule sets / bot protection need Front Door Premium |
| Cache | Azure Managed Redis off by default in dev (`deployRedis = false`; enable Balanced_B0 if the app needs a cache) | Azure Managed Redis Balanced_B1+ with high availability, cache-aside, rate-limit counters |
| Database | Azure SQL Basic | General Purpose; read replica, connection pooling, retry + jitter, circuit breaker — all **planned** (not in the Bicep/app yet) |
| Writes | synchronous | Service Bus queue `signup-emails` defined in Bicep; queue-backed writes + consumer **planned** (not in the app yet) |
| Cost | scale-to-zero (in Bicep); budget alerts **planned** | anomaly detection + hard spend cap / degradation mode — **planned** (not in the Bicep yet) |

---

## The five challenges

Each challenge needs: a **config/code artifact**, a **failure test**, and a **runbook write-up**.

| # | Challenge | Brief | Runbook |
|---|---|---|---|
| 1 | Auth & signup stampede | [challenges/01](docs/challenges/01-auth-signup-stampede.md) | [runbooks/01](runbooks/01-auth-signup-stampede.md) |
| 2 | Database failover & split-brain protection | [challenges/02](docs/challenges/02-database-failover.md) | [runbooks/02](runbooks/02-database-failover.md) |
| 3 | Zero-downtime bad deploy | [challenges/03](docs/challenges/03-bad-deploy-rollback.md) | [runbooks/03](runbooks/03-bad-deploy-rollback.md) |
| 4 | Secret leak & blast-radius containment | [challenges/04](docs/challenges/04-secret-leak-containment.md) | [runbooks/04](runbooks/04-secret-leak-containment.md) |
| 5 | Observability under blindness | [challenges/05](docs/challenges/05-observability.md) | [runbooks/05](runbooks/05-observability.md) |

---

## Quick start

```bash
# 1. Prerequisites: Azure CLI + Bicep, Node 20+, k6
az bicep install

# 2. Deploy the cheap baseline (dev)
az group create -n rg-viral-dev -l uksouth
export SQL_ADMIN_PASSWORD='<strong-password>'
az deployment group create -g rg-viral-dev \
  --template-file infra/bicep/main.bicep \
  --parameters infra/bicep/environments/dev.bicepparam

# 3. Run the viral-spike load test against your Front Door URL (after step 2)
k6 run load-tests/k6-viral-spike.js -e BASE_URL=https://<your-frontdoor-endpoint>
```

Redis is off in dev by default (`deployRedis = false` in `dev.bicepparam`); set `deployRedis = true` if your app needs a cache (Balanced_B0).

GitHub Actions (OIDC) deployment setup: [`docs/deployment.md`](docs/deployment.md).

---

## Rules / non-negotiables

- **No secrets in the repo** — connection strings, SAS tokens and service principal secrets never get
  committed. GitHub Actions uses **OIDC federation**; the app uses **Managed Identity**. Parameter files use
  `readEnvironmentVariable()` (see `environments/*.bicepparam`).
- **Everything is Infrastructure-as-Code** — the portal is for reading, not clicking.
- **Honest RPO/RTO numbers** — state them where you claim resilience (see `docs/adr/`).
- **Cost numbers are estimates** — replace with Azure Pricing Calculator figures for your region before
  quoting them.
- **Evidence matters** — load-test output, chaos-drill logs and screenshots live in the repo (size them down).

## Grading rubric

See [`docs/grading-rubric.md`](docs/grading-rubric.md) (Pass / Strong Hire criteria).

---

*MIT Licence — © 2026 Md Shaibaz Fardeen*
