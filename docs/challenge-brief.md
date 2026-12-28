# Azure Cloud Engineering Challenge — 2-week candidate assignment brief

**Candidate:** Md Shaibaz Fardeen (GitHub: @mdshaibazfardeen2-afk)
**Goal:** Prove Azure cloud-engineering skill by taking an existing full-stack app (any frontend, any
backend, any database) from a **cheap baseline** to **surviving a 10M-user viral spike** — all as code in one
GitHub repository.

> You do **not** have to write the website yourself. Bring or borrow any full-stack app (React/Vue/Angular
> frontend, Laravel/Django/Node backend, SQL or NoSQL database). The assessment is **not** the app — it is
> how you host, automate, secure, observe, scale and recover it on **Microsoft Azure**.

---

## Deadline & effort

- **Duration:** 10 working days (2 weeks)
- **Submission:** GitHub repository link + a 5-minute demo video (or live walkthrough)
- **Rule 1:** No secrets in the repo — GitHub OIDC for CI/CD, Managed Identity for the app.
- **Rule 2:** Everything in Azure is deployed by **Infrastructure as Code** (Bicep or Terraform).
- **Rule 3:** Every claim has evidence — load-test output, screenshots, logs.

---

## Required repository structure

```
azure-viral-scale-platform/
├── README.md              # overview, architecture diagram, cost trade-offs, load-test results
├── app/                   # the borrowed/existing app (frontend + backend + DB)
├── infra/
│   ├── bicep/ (or terraform/)
│   │   ├── modules/       # network, compute, DB, CDN/Front Door, Redis, WAF, ...
│   │   └── environments/  # dev.* (cost-optimised) and prod.* (scaled)
├── .github/workflows/     # CI/CD with OIDC — lint, IaC validate, deploy, rollback
├── load-tests/            # k6 or JMeter scripts: 10k baseline → spike
├── runbooks/              # incident playbooks (DB failover, cache stampede, DDoS, ...)
└── docs/
    ├── adr/               # Architecture Decision Records
    └── cost-report.md     # baseline vs spike cost projections
```

---

## Week 1 — get it live, cheaply, and safely

| Day | Deliverable |
|---|---|
| 1 | Repo created with the structure above. App runs locally with one command. |
| 2 | `infra/bicep/environments/dev.bicepparam` deploys the whole platform to a dev resource group. |
| 3 | GitHub Actions: Bicep validate on PR; OIDC deploy on push to `main` (no stored secrets). |
| 4 | App deployed behind Front Door + Managed Identity to Azure SQL / Redis. |
| 5 | Application Insights + Log Analytics wired up; first dashboard screenshot + a p95 latency alert. |

## Week 2 — make it survive the viral spike

| Day | Deliverable |
|---|---|
| 6 | Scale design: autoscale rules (HTTP + CPU), pre-warmed replicas, Redis cache-aside, connection pooling. |
| 7 | k6 load test: 10k baseline → 10× → spike; record p95 latency, error rate, autoscale timeline. |
| 8 | Challenges 1–3 implemented and tested (signup stampede, DB failover, bad deploy rollback). |
| 9 | Challenges 4–5 implemented and tested (secret-leak blast radius, observability). |
| 10 | Chaos game day + runbooks, ADRs, cost report, README cleaned, demo video recorded. |

---

## The five challenges (each: code/config artifact + failure test + runbook)

1. **Auth & signup stampede** — 500k signups/min + credential-stuffing bots. Rate limiting, WAF bot
   rules, CAPTCHA/Turnstile notes, idempotency keys, queue-backed welcome emails.
2. **Database failover & split-brain protection** — primary DB zone outage mid-campaign. Zone/geo
   redundancy or documented RPO/RTO, retry with jitter, circuit breakers, read-only fallback mode.
3. **Zero-downtime bad deploy** — a buggy release ships at peak. Staging slots / canary or blue-green,
   automated smoke tests, instant rollback workflow.
4. **Secret leak & blast-radius containment** — app container compromised. VNet isolation, Private
   Endpoints, Managed Identity (no passwords in env), least-privilege RBAC.
5. **Observability under blindness** — "the site is slow" with no clear logs. App Insights distributed
   tracing, p95/p99 alerts, error-budget dashboard export.

Full specs (and the answer templates) are in [`docs/challenges/`](challenges/) and [`runbooks/`](../runbooks/).

---

## Acceptance criteria

- [ ] `az deployment group create` (or `terraform apply`) reproduces the whole platform from an empty
      resource group.
- [ ] GitHub Actions deploys via **OIDC** — no client secret, connection string or password in the repo.
- [ ] App is reachable over HTTPS through Front Door; static assets cached at the edge.
- [ ] Autoscaling demonstrated with k6 results (before vs after) — p95 latency and error-rate numbers shown.
- [ ] A bad deployment is rolled back without downtime (tested, with workflow link).
- [ ] Each of the 5 challenges has: artifact + failure test + runbook.
- [ ] `docs/adr/` has at least 3 ADRs; `docs/cost-report.md` compares baseline vs spike.
- [ ] Chaos drill: one documented failure (kill a replica / throttle Redis) with alert + recovery time.

## Out of scope

- Writing the website itself (borrow/adapt one; link the source).
- Production data or real customer information.
- Kubernetes cluster administration for its own sake (choose the simplest Azure service that meets the need
  and justify it in an ADR).

## Submission

1. Push the repo (public) to GitHub: `azure-viral-scale-platform` (or similar).
2. `README.md` must answer in one screen: what is this, what did you prove, where is the evidence.
3. Add the load-test output and 4–6 screenshots under `docs/evidence/` (keep them small).
4. A 5-minute demo video: architecture → deploy → load test → chaos drill → runbook walk-through.
